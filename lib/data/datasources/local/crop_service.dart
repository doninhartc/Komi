import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../../core/errors/failures.dart';

/// Gera recortes em resolução original, guardados no armazenamento interno
/// do app — nunca junto aos arquivos originais (RF-029, RN-020).
class CropService {
  CropService(this._directory);
  final Future<Directory> _directory;

  /// Recorta [sourcePath] na região normalizada (0–1) e grava um PNG.
  /// A conversão para pixels acontece sobre a imagem já orientada.
  Future<String> create({
    required String sourcePath,
    required int comicId,
    required int page,
    required double left,
    required double top,
    required double right,
    required double bottom,
  }) async {
    final dir = await _directory;
    await dir.create(recursive: true);
    final out = p.join(
      dir.path,
      'c${comicId}_p${page + 1}_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await Isolate.run(() {
      final decoded = img.decodeImage(File(sourcePath).readAsBytesSync());
      if (decoded == null) throw const CorruptedFileFailure('Página ilegível');
      final o = img.bakeOrientation(decoded);
      final x = (left * o.width).round().clamp(0, o.width - 1);
      final y = (top * o.height).round().clamp(0, o.height - 1);
      final w = ((right * o.width).round() - x).clamp(1, o.width - x);
      final h = ((bottom * o.height).round() - y).clamp(1, o.height - y);
      final crop = img.copyCrop(o, x: x, y: y, width: w, height: h);
      File(out).writeAsBytesSync(img.encodePng(crop, level: 6));
    });
    return out;
  }
}
