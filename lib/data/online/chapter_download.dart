import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import 'mangadex_client.dart';

/// Baixa um capítulo do MangaDex (pela API oficial, at-home) e monta um CBZ
/// na pasta [destDir]. Devolve o caminho do arquivo. Só serve ao MangaDex:
/// nunca extrai imagens de páginas de terceiros.
Future<String> downloadChapterAsCbz(
  MangaDexClient client, {
  required OnlineManga manga,
  required OnlineChapter chapter,
  required Directory destDir,
  void Function(int done, int total)? onProgress,
  bool Function()? isCancelled,
}) async {
  final home = await client.atHome(chapter.id);
  final urls = home.urls;
  final cbz = Archive();
  for (final (i, url) in urls.indexed) {
    if (isCancelled?.call() ?? false) throw const OnlineFailure('Cancelado.');
    onProgress?.call(i, urls.length);
    final bytes = await client.fetchImage(url);
    final ext = p.extension(home.files[i]).toLowerCase();
    final name = '${(i + 1).toString().padLeft(4, '0')}$ext';
    // Imagens já são comprimidas: guardar sem recomprimir.
    cbz.add(ArchiveFile.noCompress(name, bytes.length, bytes));
  }
  onProgress?.call(urls.length, urls.length);
  destDir.createSync(recursive: true);
  final nome = _seguro(
    '${manga.title} - ${chapter.label} (${chapter.language})',
  );
  final out = File(p.join(destDir.path, '$nome.cbz'));
  out.writeAsBytesSync(ZipEncoder().encodeBytes(cbz, level: 0));
  return out.path;
}

String _seguro(String s) {
  final t = s.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim();
  return t.length > 120 ? t.substring(0, 120) : t;
}
