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
        json.forEach((k, v) => mapa[k] = {...(v as List).cast<String>()});
      }
    } catch (_) {} // arquivo corrompido: começa sem correções
    return _removidos = mapa;
  }

  /// Correção manual (RF-018): descarta um balão identificado errado. Vale
  /// para sempre para esta página e fica salvo no aparelho.
  Future<void> removerBalao(String caminhoArquivo, BubbleBox caixa) async {
    final mapa = await _carregarRemovidos();
    mapa.putIfAbsent(caminhoArquivo, () => {}).add(_chave(caixa));
    try {
      await (await _arquivoCorrecoes()).writeAsString(
        jsonEncode({for (final e in mapa.entries) e.key: e.value.toList()}),
      );
    } catch (_) {} // sem permissão de escrita: vale só nesta sessão
    _cache.remove(caminhoArquivo);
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
      return removidas == null
          ? caixas
          : [
              for (final c in caixas)
                if (!removidas.contains(_chave(c))) c,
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
