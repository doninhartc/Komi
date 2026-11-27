import '../entities/comic.dart';
import '../repositories/comic_repository.dart';
import '../repositories/scan_ports.dart';
import 'comic_file_rules.dart';
import 'scan_planner.dart';

enum ImportOutcome { added, existing, relinked }

class ImportResult {
  const ImportResult(this.outcome, this.comicId);
  final ImportOutcome outcome;
  final int comicId;
}

/// Cadastra uma obra candidata na biblioteca (RF-003, RF-004, RF-005,
/// RF-073). Usado pelo escaneamento e pela adição manual.
class ComicImporter {
  ComicImporter({
    required this.comics,
    required this.series,
    required this.inspector,
  });

  final ComicRepository comics;
  final SeriesRepository series;
  final ComicInspector inspector;

  /// [libraryFolderId] é nulo para obras adicionadas manualmente.
  Future<ImportResult> import(ScanCandidate c, {int? libraryFolderId}) async {
    final identifier = localSourceIdentifier(c.path);

    // Já cadastrada: não duplica (RN-008).
    final current = await comics.findBySourceIdentifier(identifier);
    if (current != null) {
      if (c.isFolder && current.pageCount != c.imagePaths.length) {
        await comics.update(current.copyWith(pageCount: c.imagePaths.length));
      }
      return ImportResult(ImportOutcome.existing, current.id);
    }

    final info = await inspector.inspect(c);

    // Mesmo conteúdo de uma obra indisponível: a obra mudou de lugar.
    // Revincula preservando progresso e metadados (RF-005, RN-009).
    final moved = (await comics.findByFingerprint(info.fingerprint))
        .where((m) => !m.isAvailable)
        .toList();
    if (moved.length == 1) {
      final m = moved.single;
      await comics.update(
        m.copyWith(
          sourceType: c.type,
          sourcePath: c.path,
          sourceIdentifier: identifier,
          libraryFolderId: libraryFolderId ?? m.libraryFolderId,
          pageCount: info.pageCount,
          coverPath: m.coverPath ?? info.coverPath,
          isAvailable: true,
        ),
      );
      return ImportResult(ImportOutcome.relinked, m.id);
    }

    final meta = info.metadata;
    final seriesName = meta?.series?.trim();
    final seriesId = (seriesName != null && seriesName.isNotEmpty)
        ? await series.ensure(seriesName)
        : null;
    final id = await comics.insert(
      ComicDraft(
        title: resolveTitle(meta, c.path, isFolder: c.isFolder),
        sourceType: c.type,
        sourcePath: c.path,
        sourceIdentifier: identifier,
        fingerprint: info.fingerprint,
        coverPath: info.coverPath,
        libraryFolderId: libraryFolderId,
        pageCount: info.pageCount,
        description: meta?.summary,
        author: meta?.writer,
        artist: meta?.penciller,
        publisher: meta?.publisher,
        genre: meta?.genre,
        seriesId: seriesId,
        seriesNumber: meta?.numericNumber,
      ),
    );
    return ImportResult(ImportOutcome.added, id);
  }
}
