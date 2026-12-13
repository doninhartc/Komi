import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../core/vision/bubble_detector.dart';
import '../../../core/vision/bubble_model_store.dart';
import '../../../core/vision/classic_bubble_detector.dart';

/// Detecta os balões de cada página do documento, com cache por página.
///
/// O modelo é baixado na primeira detecção (ver [garantirModeloBaixado]).
/// Só roda no aparelho (D-ON-12). Falhas (sem rede, hash errado, arquivo
/// ilegível) viram `null`, nunca erro para o leitor.
class BalloonService {
  BalloonService({
    Future<String> Function()? obterModelo,
    Future<File> Function()? arquivoCorrecoes,
  }) : _obterModelo = obterModelo ?? (() => garantirModeloBaixado()),
       _arquivoCorrecoes = arquivoCorrecoes ?? _arquivoPadrao;

  static Future<File> _arquivoPadrao() async => File(
    '${(await getApplicationSupportDirectory()).path}/balloon_corrections.json',
  );

  final Future<File> Function() _arquivoCorrecoes;
  final _adicionados = <String, List<BubbleBox>>{};
  Map<String, Set<String>>?
  _removidos; // caminho da página -> chaves de caixas removidas

  final Future<String> Function() _obterModelo;
  BubbleDetector? _detector;
  final _cache = <String, Future<List<BubbleBox>?>>{};

  /// Balões da página [caminhoArquivo] (chave de cache: o caminho).
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) =>
      _cache.putIfAbsent(caminhoArquivo, () => _detectar(caminhoArquivo));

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
    _cache.remove(caminhoArquivo);
  }

  /// Correção manual (RF-018): acrescenta um balão que a detecção perdeu.
  Future<void> adicionarBalao(String caminhoArquivo, BubbleBox caixa) async {
    await _carregarRemovidos();
    _adicionados.putIfAbsent(caminhoArquivo, () => []).add(caixa);
    await _salvar();
    _cache.remove(caminhoArquivo);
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

  Future<List<BubbleBox>?> _detectar(String caminhoArquivo) async {
    try {
      final detector = _detector ??= BubbleDetector(
        caminhoModelo: await _obterModelo(),
      );
      final bytes = await File(caminhoArquivo).readAsBytes();
      final pagina = img.decodeImage(bytes);
      if (pagina == null) return null;
      final caixas = await detector.detectar(pagina);
      final removidas = (await _carregarRemovidos())[caminhoArquivo];
      return [
        for (final c in caixas)
          if (removidas == null || !removidas.contains(_chave(c))) c,
        ...?_adicionados[caminhoArquivo],
      ];
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    _cache.clear();
    await _detector?.fechar();
    _detector = null;
  }
}
