import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Miniaturas de capa no armazenamento interno do app — nunca junto aos
/// arquivos originais (princípio 6).
class CoverStore {
  CoverStore(this._directory);

  /// Diretório base (ex.: `<app support>/covers`).
  final Future<Directory> _directory;

  static const maxWidth = 360;

  String _prefix(String key) => sha1.convert(utf8.encode(key)).toString();

  /// Reduz [imageBytes] e grava como JPEG. A decodificação usa o decodificador
  /// nativo (assíncrono); a codificação JPEG roda em outro isolate.
  Future<String> save(String key, Uint8List imageBytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(imageBytes);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, h) => w > maxWidth
          ? ui.TargetImageSize(width: maxWidth)
          : ui.TargetImageSize(),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final width = image.width, height = image.height;
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    codec.dispose();
    if (rgba == null) throw const FormatException('Imagem de capa ilegível');

    final jpg = await Isolate.run(() {
      final decoded = img.Image.fromBytes(
        width: width,
        height: height,
        bytes: rgba.buffer,
        numChannels: 4,
      );
      return img.encodeJpg(decoded, quality: 85);
    });

    // Nome único por versão: a interface nunca mostra uma capa antiga em
    // cache. Versões anteriores da mesma obra são apagadas.
    final dir = await _directory;
    final prefix = _prefix(key);
    await dir.create(recursive: true);
    await for (final e in dir.list()) {
      if (e is File && p.basename(e.path).startsWith('${prefix}_')) {
        await e.delete();
      }
    }
    final path = p.join(
      dir.path,
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await File(path).writeAsBytes(jpg, flush: true);
    return path;
  }

  Future<void> delete(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
