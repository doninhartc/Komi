import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../core/vision/bubble_detector.dart';
import '../../../core/vision/bubble_postprocess.dart';
import '../../../core/vision/fatias.dart';
import '../../../core/vision/paineis.dart';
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

  /// Analisar também fatias sobrepostas da página (resolução maior). Medido
  /// no celular: acha ~3% mais balões e leva 4–6 s por página (contra ~0,5 s),
  /// por isso fica desligado por padrão.
  bool Function() usarFatias = () => false;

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
  final _paineis = <String, Painel?>{};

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

  /// Quadros da página (achados pelas calhas), ou `null` se não há calhas ou
  /// a detecção não está disponível. Vem da mesma leitura que os balões.
  Future<Painel?> paineisOf(String caminhoArquivo) async {
    if (await _brutas(caminhoArquivo) == null) return null;
    return _paineis[caminhoArquivo];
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
      final comFatias = usarFatias();
      // Leitura, decodificação, recortes e redimensionamento fora da thread da
      // interface: a página inteira e, nas grandes, fatias sobrepostas em
      // resolução maior (o modelo só enxerga 640×640 por vez).
      final preparadas = await Isolate.run(() {
        final pagina = img.decodeImage(File(caminhoArquivo).readAsBytesSync());
        if (pagina == null) return null;
        final w = pagina.width, h = pagina.height;
        final fatias = [
          (
            tensor: prepararEntrada(pagina),
            x: 0,
            y: 0,
            w: w,
            h: h,
            inteira: true,
          ),
          if (comFatias)
            for (final r in planoDeFatias(w, h))
              (
                tensor: prepararEntrada(
                  img.copyCrop(
                    pagina,
                    x: r.left.round(),
                    y: r.top.round(),
                    width: r.width.round(),
                    height: r.height.round(),
                  ),
                ),
                x: r.left.round(),
                y: r.top.round(),
                w: r.width.round(),
                h: r.height.round(),
                inteira: false,
              ),
        ];
        return (w: w, h: h, fatias: fatias, paineis: segmentarPaineis(pagina));
      });
      if (preparadas == null) {
        if (kDebugMode) debugPrint('BZ imagem ilegível: $caminhoArquivo');
        return null;
      }
      _paineis[caminhoArquivo] = preparadas.paineis;
      final sw = Stopwatch()..start();
      final todas = <RawDetection>[];
      var daInteira = 0;
      for (final f in preparadas.fatias) {
        final r = await detector.detectarPreparado(f.tensor, f.w, f.h);
        if (f.inteira) {
          daInteira = filtrarBaloes(r, limiarScore: limiarScore()).length;
          todas.addAll(r);
          continue;
        }
        final margem = f.w * 0.01;
        for (final d in r) {
          // Caixa colada numa borda interna da fatia provavelmente está cortada:
          // a fatia vizinha (sobreposta) a vê inteira.
          if ((f.x > 0 && d.x0 <= margem) ||
              (f.x + f.w < preparadas.w && d.x1 >= f.w - margem) ||
              (f.y > 0 && d.y0 <= margem) ||
              (f.y + f.h < preparadas.h && d.y1 >= f.h - margem)) {
            continue;
          }
          todas.add(
            RawDetection(
              label: d.label,
              score: d.score,
              x0: d.x0 + f.x,
              y0: d.y0 + f.y,
              x1: d.x1 + f.x,
              y1: d.y1 + f.y,
            ),
          );
        }
      }
      if (kDebugMode) {
        final n = filtrarBaloes(todas, limiarScore: limiarScore()).length;
        debugPrint(
          'BZ ${preparadas.fatias.length} passadas: $daInteira balões só na página inteira, $n com fatias, ${sw.elapsedMilliseconds} ms: ${caminhoArquivo.split('/').last}',
        );
      }
      if (kDebugMode) {
        final caixas = [
          for (final d in filtrarBaloes(todas, limiarScore: limiarScore()))
            [d.x0.round(), d.y0.round(), d.x1.round(), d.y1.round()],
        ];
        debugPrint(
          'BZ_BOXES ${jsonEncode({'pagina': caminhoArquivo.split('/').last, 'w': preparadas.w, 'h': preparadas.h, 'fatias': caixas})}',
        );
      }
      return todas;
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
