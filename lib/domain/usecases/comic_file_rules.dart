import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/utils/natural_sort.dart';
import '../entities/comic_metadata.dart';
import '../enums/source_type.dart';

/// Regras puras de identificação de arquivos (RF-003, RF-004).

const _ignoredFileNames = {'thumbs.db', 'desktop.ini', '.ds_store', '.nomedia'};

const _ignoredDirNames = {'__macosx', '.thumbnails', '.trash', '.trashed'};

/// Verdadeiro se o caminho relativo passa por pasta/arquivo oculto ou de
/// sistema que deve ser desconsiderado.
bool isIgnoredPath(String relativePath) {
  final parts = p.posix.split(relativePath.replaceAll('\\', '/'));
  for (var i = 0; i < parts.length; i++) {
    final part = parts[i].toLowerCase();
    if (part.isEmpty) continue;
    if (part.startsWith('.')) return true;
    final isLast = i == parts.length - 1;
    if (isLast
        ? _ignoredFileNames.contains(part)
        : _ignoredDirNames.contains(part)) {
      return true;
    }
  }
  return false;
}

bool isImageFile(String path) =>
    AppConstants.imageExtensions.contains(p.extension(path).toLowerCase());

/// Tipo de arquivo compactado pela extensão; `null` se não for CBZ/CBR.
SourceType? archiveTypeOf(String path) =>
    switch (p.extension(path).toLowerCase()) {
      '.cbz' => SourceType.localCbz,
      '.cbr' => SourceType.localCbr,
      _ => null,
    };

/// Seleciona, em ordem natural, as entradas de um arquivo compactado que são
/// páginas (imagens válidas, ignorando ocultos e `__MACOSX`).
List<String> selectPageEntries(Iterable<String> entryNames) {
  final pages =
      entryNames
          .map((e) => e.replaceAll('\\', '/'))
          .where((e) => !e.endsWith('/') && isImageFile(e) && !isIgnoredPath(e))
          .toList()
        ..sortNatural();
  return pages;
}

/// Localiza o `ComicInfo.xml`, preferindo o que está na raiz.
String? findComicInfoEntry(Iterable<String> entryNames) {
  String? nested;
  for (final raw in entryNames) {
    final e = raw.replaceAll('\\', '/');
    if (p.posix.basename(e).toLowerCase() != 'comicinfo.xml') continue;
    if (isIgnoredPath(e)) continue;
    if (!e.contains('/')) return e;
    nested ??= e;
  }
  return nested;
}

/// Título a partir do nome do arquivo ou pasta: sem extensão, `_` vira espaço.
String titleFromPath(String path, {required bool isFolder}) {
  final name = isFolder ? p.basename(path) : p.basenameWithoutExtension(path);
  final cleaned = name
      .replaceAll('_', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? name : cleaned;
}

/// Título final: ComicInfo `Title`, senão `Série #Número`, senão o nome
/// do arquivo ou pasta (RF-004).
String resolveTitle(
  ComicMetadata? meta,
  String path, {
  required bool isFolder,
}) {
  final title = meta?.title?.trim();
  if (title != null && title.isNotEmpty) return title;
  final series = meta?.series?.trim();
  if (series != null && series.isNotEmpty) {
    final number = meta?.number?.trim();
    return (number != null && number.isNotEmpty) ? '$series #$number' : series;
  }
  return titleFromPath(path, isFolder: isFolder);
}

/// Identificador estável de uma obra local (controle de duplicidade).
String localSourceIdentifier(String absolutePath) =>
    'local:${p.normalize(absolutePath)}';

/// Título para exibir: tira sufixos de arquivo repetido como "(1)" ou "(2)".
/// O nome real continua o mesmo no armazenamento e na edição.
String cleanTitle(String title) {
  final s = title.replaceFirst(RegExp(r'\s*\(\d{1,2}\)\s*$'), '').trim();
  return s.isEmpty ? title : s;
}
