import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/errors/failures.dart';
import '../../../core/utils/natural_sort.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/enums/source_type.dart';
import '../../../domain/reader/reader_models.dart';
import '../../../domain/repositories/document_loader.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import 'extraction_cache.dart';

/// Abre pastas de imagens, CBZ e CBR do armazenamento local.
class LocalDocumentLoader implements ComicDocumentLoader {
  LocalDocumentLoader(this.cache);
  final ExtractionCache cache;

  @override
  Future<ReaderDocument> load(Comic comic) async {
    final List<String> pages;
    switch (comic.sourceType) {
      case SourceType.localFolder:
        pages = await _folderPages(comic.sourcePath);
      case SourceType.localCbz || SourceType.localCbr:
        if (!await File(comic.sourcePath).exists()) {
          throw FileAccessFailure(
            'Arquivo não encontrado: ${comic.sourcePath}',
          );
        }
        pages = await cache.pagesFor(comic.sourcePath, comic.sourceIdentifier);
      case SourceType.drive:
        throw const UnsupportedFormatFailure(
          'Leitura do Google Drive chega na Fase 6',
        );
      case SourceType.web:
        throw const UnsupportedFormatFailure('Esta obra é um atalho de site.');
    }
    return ReaderDocument(
      title: comic.title,
      pages: [
        for (final path in pages) FilePageRef(path, label: p.basename(path)),
      ],
    );
  }

  Future<List<String>> _folderPages(String folder) async {
    final dir = Directory(folder);
    if (!await dir.exists()) {
      throw FileAccessFailure('Pasta não encontrada: $folder');
    }
    final images = <String>[];
    await for (final e in dir.list(followLinks: false)) {
      if (e is File &&
          isImageFile(e.path) &&
          !isIgnoredPath(p.basename(e.path))) {
        images.add(e.path);
      }
    }
    if (images.isEmpty) throw const CorruptedFileFailure('Pasta sem imagens');
    return images..sortNatural();
  }
}
