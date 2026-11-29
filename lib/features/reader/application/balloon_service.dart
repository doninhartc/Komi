import 'dart:io';

import 'package:image/image.dart' as img;

import '../../../core/vision/bubble_detector.dart';
import '../../../core/vision/bubble_model_store.dart';
import '../../../core/vision/classic_bubble_detector.dart';

/// Detecta os balões de cada página do documento, com cache por página.
///
/// O modelo é baixado na primeira detecção (ver [garantirModeloBaixado]).
/// Só roda no aparelho (D-ON-12). Falhas (sem rede, hash errado, arquivo
/// ilegível) viram `null`, nunca erro para o leitor.
class BalloonService {
  BalloonService({Future<String> Function()? obterModelo})
      : _obterModelo = obterModelo ?? (() => garantirModeloBaixado());

  final Future<String> Function() _obterModelo;
  BubbleDetector? _detector;
  final _cache = <String, Future<List<BubbleBox>?>>{};

  /// Balões da página [caminhoArquivo] (chave de cache: o caminho).
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) =>
      _cache.putIfAbsent(caminhoArquivo, () => _detectar(caminhoArquivo));

  Future<List<BubbleBox>?> _detectar(String caminhoArquivo) async {
    try {
      final detector = _detector ??= BubbleDetector(caminhoModelo: await _obterModelo());
      final bytes = await File(caminhoArquivo).readAsBytes();
      final pagina = img.decodeImage(bytes);
      if (pagina == null) return null;
      return await detector.detectar(pagina);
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
