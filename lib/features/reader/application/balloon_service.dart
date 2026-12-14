import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../core/vision/bubble_detector.dart';
import '../../../core/vision/bubble_postprocess.dart';
import '../../../core/vision/bubble_model_store.dart';
import '../../../core/vision/classic_bubble_detector.dart';

/// Detecta os balões de cada página do documento, com cache por página.
///
/// Não baixa o modelo (isso é pedido ao usuário na tela do leitor, ver
/// `baixarModelo`): sem modelo no aparelho devolve `null` e o leitor segue sem
/// Bubble Zoom. Só roda no aparelho (D-ON-12). Falhas viram `null` e não ficam
/// memorizadas, então a próxima chamada tenta de novo.
class BalloonService {
  BalloonService({
    Future<String?> Function()? obterModelo,
    BubbleDetector Function(String caminhoModelo)? criarDetector,
    Future<File> Function()? arquivoCorrecoes,
    Future<File> Function()? arquivoRegistro,
  }) : _obterModelo = obterModelo ?? modeloLocal,
       _criarDetector =
           criarDetector ?? ((c) => BubbleDetector(caminhoModelo: c)),
       _arquivoCorrecoes = arquivoCorrecoes ?? _arquivoPadrao,
       _arquivoRegistro = arquivoRegistro ?? _registroPadrao;

  static Future<File> _arquivoPadrao() async => File(
    '${(await getApplicationSupportDirectory()).path}/balloon_corrections.json',
  );

  static Future<File> _registroPadrao() async => File(
    '${(await getApplicationSupportDirectory()).path}/balloon_corrections_log.jsonl',
  );

  final Future<File> Function() _arquivoRegistro;

  /// Score mínimo para um balão valer (sensibilidade da detecção). Pode mudar
  /// com o app aberto: vale na próxima leitura, sem rodar o modelo de novo.
  double Function() limiarScore = () => 0.5;

  final Future<File> Function() _arquivoCorrecoes;
  final _adicionados = <String, List<BubbleBox>>{};
  Map<String, Set<String>>?
  _removidos; // caminho da página -> chaves de caixas removidas

  final Future<String?> Function() _obterModelo;
  final BubbleDetector Function(String) _criarDetector;
  BubbleDetector? _detector;

  /// Detecções brutas por página (as correções são aplicadas na leitura, então
  /// corrigir não refaz a detecção). Só guarda sucesso.
  final _cache = <String, Future<List<RawDetection>?>>{};

  /// Balões da página [caminhoArquivo] com as correções do usuário, ou `null`
  /// se não foi possível detectar (sem modelo, imagem ilegível, erro).
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) async {
    final lidas = await _brutas(caminhoArquivo);
    if (lidas == null) return null;
    final brutas = [
      for (final d in filtrarBaloes(lidas, limiarScore: limiarScore()))
        BubbleBox(d.x0.round(), d.y0.round(), d.x1.round(), d.y1.round()),
    ];
    final removidas = (await _carregarRemovidos())[caminhoArquivo];
    return [
      for (final c in brutas)
        if (removidas == null || !removidas.contains(_chave(c))) c,
      ...?_adicionados[caminhoArquivo],
    ];
  }

  Future<List<RawDetection>?> _brutas(String caminhoArquivo) async {
    final futuro = _cache.putIfAbsent(
      caminhoArquivo,
      () => _detectar(caminhoArquivo),
    );
    final r = await futuro;
    if (r == null)
      _cache.remove(caminhoArquivo); // falha: permite nova tentativa
    return r;
  }

  static String _chave(BubbleBox c) =>
      '${c.x0.round()},${c.y0.round()},${c.x1.round()},${c.y1.round()}';

  Future<Map<String, Set<String>>> _carregarRemovidos() async {
    if (_removidos != null) return _removidos!;
    final mapa = <String, Set<String>>{};
    try {
      final f = await _arquivoCorrecoes();
      if (await f.exists()) {
        final json = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        (json['removidos'] as Map<String, dynamic>? ?? {}).forEach(
          (k, v) => mapa[k] = {...(v as List).cast<String>()},
        );
        (json['adicionados'] as Map<String, dynamic>? ?? {}).forEach(
          (k, v) => _adicionados[k] = [
            for (final b in v as List)
              BubbleBox(b[0] as int, b[1] as int, b[2] as int, b[3] as int),
          ],
        );
      }
    } catch (_) {} // arquivo corrompido: começa sem correções
    return _removidos = mapa;
  }

  /// Correção manual (RF-018): descarta um balão identificado errado. Vale
  /// para sempre para esta página e fica salvo no aparelho.
  Future<void> removerBalao(String caminhoArquivo, BubbleBox caixa) async {
    final mapa = await _carregarRemovidos();
    final extras = _adicionados[caminhoArquivo];
    // Remover um balão adicionado à mão o apaga de vez.
    if (extras != null && extras.any((c) => _chave(c) == _chave(caixa))) {
      extras.removeWhere((c) => _chave(c) == _chave(caixa));
    } else {
      mapa.putIfAbsent(caminhoArquivo, () => {}).add(_chave(caixa));
    }
    await _salvar();
    await _registrar('removeu', caminhoArquivo, caixa);
  }

  /// Correção manual (RF-018): acrescenta um balão que a detecção perdeu.
  Future<void> adicionarBalao(String caminhoArquivo, BubbleBox caixa) async {
    await _carregarRemovidos();
    _adicionados.putIfAbsent(caminhoArquivo, () => []).add(caixa);
    await _salvar();
    await _registrar('adicionou', caminhoArquivo, caixa);
  }

  /// Registro local, uma linha JSON por correção (para ajustar o limiar ou
  /// re-treinar o modelo fora do app). Fica só no aparelho.
  Future<void> _registrar(String acao, String caminho, BubbleBox c) async {
    try {
      final linha = jsonEncode({
        'quando': DateTime.now().toIso8601String(),
        'acao': acao,
        'pagina': caminho,
        'caixa': [c.x0, c.y0, c.x1, c.y1],
        'limiar': limiarScore(),
      });
      await (await _arquivoRegistro()).writeAsString(
        '$linha\n',
        mode: FileMode.append,
      );
    } catch (_) {} // o registro é auxiliar: nunca atrapalha a correção
  }

  Future<void> _salvar() async {
    try {
      await (await _arquivoCorrecoes()).writeAsString(
        jsonEncode({
          'removidos': {
            for (final e in _removidos!.entries) e.key: e.value.toList(),
          },
          'adicionados': {
            for (final e in _adicionados.entries)
              e.key: [
                for (final c in e.value) [c.x0, c.y0, c.x1, c.y1],
              ],
          },
        }),
      );
    } catch (_) {} // sem permissão de escrita: vale só nesta sessão
  }

  Future<List<RawDetection>?> _detectar(String caminhoArquivo) async {
    try {
      final modelo = await _obterModelo();
      if (modelo == null) return null;
      final detector = _detector ??= _criarDetector(modelo);
      // Leitura, decodificação e redimensionamento fora da thread da interface.
      final preparada = await Isolate.run(() {
        final pagina = img.decodeImage(File(caminhoArquivo).readAsBytesSync());
        if (pagina == null) return null;
        return (prepararEntrada(pagina), pagina.width, pagina.height);
      });
      if (preparada == null) {
        if (kDebugMode) debugPrint('BZ imagem ilegível: $caminhoArquivo');
        return null;
      }
      final sw = Stopwatch()..start();
      final r = await detector.detectarPreparado(
        preparada.$1,
        preparada.$2,
        preparada.$3,
      );
      if (kDebugMode) {
        final n = filtrarBaloes(r, limiarScore: limiarScore()).length;
        debugPrint(
          'BZ detectou $n balões (${r.length} brutas) em ${sw.elapsedMilliseconds} ms: $caminhoArquivo',
        );
      }
      return r;
    } catch (e) {
      if (kDebugMode) debugPrint('BZ falhou em $caminhoArquivo: $e');
      return null;
    }
  }

  Future<void> dispose() async {
    _cache.clear();
    await _detector?.fechar();
    _detector = null;
  }
}
