import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Miniaturas de capa no armazenamento interno do app — nunca junto aos
/// arquivos originais (princípio 6).
class CoverStore {
  CoverStore(this._directory);

  /// Diretório base (ex.: `<app support>/covers`).
  final Future<Directory> _directory;

  static const maxWidth = 360;

  Future<String> pathFor(String key) async {
    final dir = await _directory;
    return p.join(dir.path, '${sha1.convert(utf8.encode(key))}.jpg');
  }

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

    final path = await pathFor(key);
    await File(path).parent.create(recursive: true);
    await File(path).writeAsBytes(jpg, flush: true);
    // Garante que a interface mostre a nova versão se a capa foi refeita.
    await FileImage(File(path)).evict();
    return path;
  }

  Future<void> delete(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
