import 'dart:io';

import 'package:image/image.dart' as img;

import '../../../core/vision/bubble_detector.dart';
import '../../../core/vision/classic_bubble_detector.dart';

/// Caminho do modelo empacotado (D-BZ-2: empacotar no APK).
/// Enquanto o arquivo não estiver em `assets/`, o serviço devolve `null` e o
/// leitor funciona sem Bubble Zoom.
const bubbleModelAsset = 'assets/models/detector_int8.onnx';

/// Detecta os balões de cada página do documento, com cache por página.
///
/// Só roda no aparelho (D-ON-12). Falhas (modelo ausente, arquivo ilegível)
/// viram `null`, nunca erro para o leitor.
class BalloonService {
  BalloonService({String modelAsset = bubbleModelAsset})
      : _detector = BubbleDetector(caminhoModeloAsset: modelAsset);

  final BubbleDetector _detector;
  final _cache = <String, Future<List<BubbleBox>?>>{};

  /// Balões da página [caminhoArquivo] (chave de cache: o caminho).
  Future<List<BubbleBox>?> balloonsOf(String caminhoArquivo) =>
      _cache.putIfAbsent(caminhoArquivo, () => _detectar(caminhoArquivo));

  Future<List<BubbleBox>?> _detectar(String caminhoArquivo) async {
    try {
      final bytes = await File(caminhoArquivo).readAsBytes();
      final pagina = img.decodeImage(bytes);
      if (pagina == null) return null;
      return await _detector.detectar(pagina);
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    _cache.clear();
    await _detector.fechar();
  }
}
