import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';

import '../../../core/errors/failures.dart';

/// Entrada de um arquivo compactado.
class ArchiveEntry {
  const ArchiveEntry(this.name, this.size);
  final String name;
  final int size;
}

/// Formato real do arquivo, detectado pela assinatura (não pela extensão):
/// é comum encontrar `.cbr` que na verdade são ZIP, e vice-versa.
enum ArchiveFormat { zip, rar, sevenZip, unknown }

ArchiveFormat detectArchiveFormat(List<int> h) {
  bool starts(List<int> sig) {
    if (h.length < sig.length) return false;
    for (var i = 0; i < sig.length; i++) {
      if (h[i] != sig[i]) return false;
    }
    return true;
  }

  if (starts([0x50, 0x4B, 0x03, 0x04]) || starts([0x50, 0x4B, 0x05, 0x06])) {
    return ArchiveFormat.zip;
  }
  if (starts([0x52, 0x61, 0x72, 0x21, 0x1A, 0x07])) return ArchiveFormat.rar;
  if (starts([0x37, 0x7A, 0xBC, 0xAF, 0x27, 0x1C])) return ArchiveFormat.sevenZip;
  return ArchiveFormat.unknown;
}

Future<ArchiveFormat> detectFileFormat(String path) async {
  final raf = await File(path).open();
  try {
    return detectArchiveFormat(await raf.read(8));
  } finally {
    await raf.close();
  }
}

/// Leitura somente-leitura de arquivos compactados.
abstract interface class ArchiveReader {
  Future<List<ArchiveEntry>> list(String path);
  Future<Uint8List> read(String path, String entry);
}

/// ZIP/CBZ em Dart puro, executado fora da thread de UI.
class ZipArchiveReader implements ArchiveReader {
  const ZipArchiveReader();

  @override
  Future<List<ArchiveEntry>> list(String path) => Isolate.run(() {
        final input = InputFileStream(path);
        try {
          final archive = ZipDecoder().decodeStream(input, throwOnError: true);
          return [
            for (final f in archive.files)
              if (f.isFile) ArchiveEntry(f.name, f.size),
          ];
        } catch (e) {
          throw CorruptedFileFailure('ZIP inválido: $path', e);
        } finally {
          input.closeSync();
        }
      });

  @override
  Future<Uint8List> read(String path, String entry) => Isolate.run(() {
        final input = InputFileStream(path);
        try {
          final archive = ZipDecoder().decodeStream(input, throwOnError: true);
          final file = archive.findFile(entry);
          if (file == null) throw NotFoundFailure('Entrada ausente: $entry');
          final bytes = file.readBytes();
          if (bytes == null) throw CorruptedFileFailure('Falha ao ler $entry');
          return Uint8List.fromList(bytes);
        } on Failure {
          rethrow;
        } catch (e) {
          throw CorruptedFileFailure('ZIP inválido: $path', e);
        } finally {
          input.closeSync();
        }
      });
}

/// RAR/CBR (RAR4 e RAR5) via canal nativo com 7-Zip-JBinding.
class NativeArchiveReader implements ArchiveReader {
  const NativeArchiveReader();

  static const _channel = MethodChannel('dev.komi/archive');

  Failure _map(PlatformException e, String path) => switch (e.code) {
        'NOT_FOUND' => NotFoundFailure(e.message ?? 'Entrada ausente', e),
        _ => CorruptedFileFailure('Arquivo ilegível: $path', e.message),
      };

  @override
  Future<List<ArchiveEntry>> list(String path) async {
    try {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'list',
        {'path': path},
      );
      return [
        for (final m in raw ?? const <Map<Object?, Object?>>[])
          if (m['dir'] != true)
            ArchiveEntry(m['name']! as String, (m['size'] as num?)?.toInt() ?? 0),
      ];
    } on PlatformException catch (e) {
      throw _map(e, path);
    }
  }

  @override
  Future<Uint8List> read(String path, String entry) async {
    try {
      final bytes = await _channel.invokeMethod<Uint8List>(
        'read',
        {'path': path, 'entry': entry},
      );
      if (bytes == null) throw CorruptedFileFailure('Falha ao ler $entry');
      return bytes;
    } on PlatformException catch (e) {
      throw _map(e, path);
    }
  }

  /// Extrai tudo em uma passada (rápido para RAR sólido). Retorna os nomes
  /// relativos gravados em [destDir].
  Future<List<String>> extractAll(String path, String destDir) async {
    try {
      final names = await _channel.invokeListMethod<String>(
        'extractAll',
        {'path': path, 'destDir': destDir},
      );
      return names ?? const [];
    } on PlatformException catch (e) {
      throw _map(e, path);
    }
  }
}

/// Escolhe o leitor pelo conteúdo real do arquivo.
class ArchiveReaderResolver {
  const ArchiveReaderResolver({
    this.zip = const ZipArchiveReader(),
    this.native = const NativeArchiveReader(),
  });

  final ArchiveReader zip;
  final ArchiveReader native;

  Future<ArchiveReader> forFile(String path) async {
    return switch (await detectFileFormat(path)) {
      ArchiveFormat.zip => zip,
      ArchiveFormat.rar || ArchiveFormat.sevenZip => native,
      ArchiveFormat.unknown =>
        throw UnsupportedFormatFailure('Formato não reconhecido: $path'),
    };
  }
}
