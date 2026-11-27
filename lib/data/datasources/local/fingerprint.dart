import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// Impressão digital de conteúdo usada para reconhecer uma obra que mudou de
/// lugar (RF-005). Barata: não lê o arquivo inteiro.

const _chunk = 64 * 1024;

/// Arquivo: SHA-1 de tamanho + primeiros 64 KB + últimos 64 KB.
Future<String> fileFingerprint(String path) => Isolate.run(() {
  final raf = File(path).openSync();
  try {
    final size = raf.lengthSync();
    final head = raf.readSync(math.min(_chunk, size));
    var tail = <int>[];
    if (size > _chunk) {
      raf.setPositionSync(math.max(_chunk, size - _chunk));
      tail = raf.readSync(_chunk);
    }
    final digest = sha1.convert([...utf8.encode('$size:'), ...head, ...tail]);
    return 'f1:$digest';
  } finally {
    raf.closeSync();
  }
});

/// Pasta de imagens: SHA-1 dos nomes e tamanhos das páginas, na ordem.
Future<String> folderFingerprint(List<String> imagePaths) => Isolate.run(() {
  final buffer = StringBuffer();
  for (final path in imagePaths) {
    buffer
      ..write(p.basename(path))
      ..write(':')
      ..write(File(path).lengthSync())
      ..write('\n');
  }
  return 'd1:${sha1.convert(utf8.encode(buffer.toString()))}';
});
