import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/failures.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import 'archive_reader.dart';

/// Páginas de CBZ/CBR extraídas para o cache do app antes da leitura.
///
/// A extração usa o libarchive nativo em uma única passada (eficiente também
/// para RAR sólido); depois disso as páginas são arquivos comuns, o que deixa
/// a renderização e as miniaturas rápidas. O arquivo original só é lido.
/// Mantém as [maxEntries] obras usadas mais recentemente (RF-038 tratará a
/// limpeza manual).
class ExtractionCache {
  ExtractionCache(
    this._root, {
    this.native = const NativeArchiveReader(),
    this.maxEntries = 5,
    this.maxBytes = 1024 * 1024 * 1024,
  });

  final Future<Directory> _root;
  final NativeArchiveReader native;
  final int maxEntries;

  /// Teto de espaço do cache (padrão 1 GB). A obra em uso nunca é apagada.
  final int maxBytes;

  static const _manifestName = '.komi_pages.json';

  /// Caminhos absolutos das páginas, em ordem natural.
  Future<List<String>> pagesFor(String archivePath, String key) async {
    final root = await _root;
    final dir = Directory(
      p.join(root.path, sha1.convert(utf8.encode(key)).toString()),
    );
    final manifest = File(p.join(dir.path, _manifestName));
    final stamp = await _stamp(archivePath);

    if (await manifest.exists()) {
      try {
        final data =
            jsonDecode(await manifest.readAsString()) as Map<String, dynamic>;
        if (data['stamp'] == stamp) {
          await manifest.setLastModified(DateTime.now());
          return [
            for (final rel in (data['pages'] as List).cast<String>())
              p.join(dir.path, rel),
          ];
        }
      } catch (_) {
        // Manifesto ilegível: extrai de novo.
      }
    }

    final tmp = Directory('${dir.path}.tmp');
    if (await tmp.exists()) await tmp.delete(recursive: true);
    final written = await native.extractAll(archivePath, tmp.path);
    final pages = selectPageEntries(written);
    if (pages.isEmpty) {
      await tmp.delete(recursive: true);
      throw const CorruptedFileFailure('Nenhuma página de imagem encontrada');
    }
    if (await dir.exists()) await dir.delete(recursive: true);
    await tmp.rename(dir.path);
    await File(p.join(dir.path, _manifestName))
        .writeAsString(jsonEncode({'stamp': stamp, 'pages': pages}));
    await _evict(root, keep: dir.path);
    return [for (final rel in pages) p.join(dir.path, rel)];
  }

  Future<String> _stamp(String path) async {
    final stat = await File(path).stat();
    return '${stat.size}:${stat.modified.millisecondsSinceEpoch}';
  }

  /// Apaga as obras mais antigas até caber nos limites, poupando [keep].
  Future<void> trim({required String keep}) async =>
      _evict(await _root, keep: keep);

  Future<void> _evict(Directory root, {required String keep}) async {
    final entries = <(Directory, DateTime)>[];
    await for (final e in root.list(followLinks: false)) {
      if (e is! Directory || e.path == keep || e.path.endsWith('.tmp')) {
        continue;
      }
      final m = File(p.join(e.path, _manifestName));
      entries.add((
        e,
        await m.exists() ? await m.lastModified() : DateTime(2000),
      ));
    }
    entries.sort((a, b) => b.$2.compareTo(a.$2));
    // Mais recentes primeiro: mantém enquanto couber no limite de obras e de bytes.
    var used = await _dirSize(Directory(keep));
    var kept = 1;
    for (final (dir, _) in entries) {
      final size = await _dirSize(dir);
      if (kept < maxEntries && used + size <= maxBytes) {
        kept++;
        used += size;
        continue;
      }
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  Future<int> _dirSize(Directory d) async {
    var total = 0;
    if (!await d.exists()) return 0;
    await for (final e in d.list(recursive: true, followLinks: false)) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  /// "Limpar cache": apaga todas as obras extraídas. Os arquivos originais e a
  /// biblioteca não são tocados; a próxima abertura extrai de novo.
  Future<void> clear() async {
    final root = await _root;
    await for (final e in root.list(followLinks: false)) {
      try {
        await e.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Tamanho ocupado pelo cache de leitura.
  Future<int> sizeInBytes() async {
    final root = await _root;
    var total = 0;
    await for (final e in root.list(recursive: true, followLinks: false)) {
      if (e is File) total += await e.length();
    }
    return total;
  }
}
