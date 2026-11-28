import '../entities/library_folder.dart';
import '../enums/enums.dart';
import '../repositories/comic_repository.dart';
import '../repositories/library_folder_repository.dart';
import '../repositories/scan_ports.dart';
import 'comic_importer.dart';
import 'scan_planner.dart';

enum ScanStage { checking, listing, processing }

sealed class ScanEvent {
  const ScanEvent();
}

/// Andamento do escaneamento (RF-003: "apresentar o andamento").
final class ScanProgress extends ScanEvent {
  const ScanProgress({
    required this.stage,
    required this.folderPath,
    this.processed = 0,
    this.total = 0,
    this.currentPath,
  });

  final ScanStage stage;
  final String folderPath;
  final int processed;
  final int total;
  final String? currentPath;

  double? get fraction => total == 0 ? null : processed / total;
}

final class ScanCompleted extends ScanEvent {
  const ScanCompleted(this.summary);
  final ScanSummary summary;
}

/// Resumo final (RF-003: "apresentar um resumo do resultado").
class ScanSummary {
  const ScanSummary({
    required this.foldersScanned,
    required this.found,
    required this.added,
    required this.alreadyInLibrary,
    required this.relinked,
    required this.becameUnavailable,
    required this.becameAvailable,
    required this.issues,
    required this.cancelled,
    required this.duration,
  });

  final int foldersScanned;
  final int found;
  final int added;
  final int alreadyInLibrary;
  final int relinked;
  final int becameUnavailable;
  final int becameAvailable;
  final List<ScanIssue> issues;
  final bool cancelled;
  final Duration duration;
}

/// Sinal de cancelamento verificado entre uma obra e outra.
class ScanCancellation {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// Escaneia diretórios autorizados e atualiza a biblioteca (RF-003, RF-005).
///
/// Nunca altera arquivos: só lê o sistema de arquivos e grava no banco.
class ScanLibrary {
  ScanLibrary({
    required this.comics,
    required this.folders,
    required this.series,
    required this.history,
    required this.fileSystem,
    required this.inspector,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now,
       _importer = ComicImporter(
         comics: comics,
         series: series,
         inspector: inspector,
       );

  final ComicRepository comics;
  final LibraryFolderRepository folders;
  final SeriesRepository series;
  final ScanHistoryRepository history;
  final FileSystemGateway fileSystem;
  final ComicInspector inspector;
  final DateTime Function() _now;
  final ComicImporter _importer;

  Stream<ScanEvent> call(
    List<LibraryFolder> targets, {
    ScanCancellation? cancellation,
  }) async* {
    final started = _now();
    final cancel = cancellation ?? ScanCancellation();
    final issues = <ScanIssue>[];
    var found = 0, added = 0, existing = 0, relinked = 0;
    var foldersScanned = 0;

    // 1. Disponibilidade de tudo o que já está cadastrado (RF-005). Vem antes
    //    para que obras movidas possam ser revinculadas no passo 2.
    yield ScanProgress(stage: ScanStage.checking, folderPath: '');
    final (lost, restored) = await _refreshAvailability();

    // 2. Cada diretório autorizado.
    for (final folder in targets) {
      if (cancel.isCancelled) break;
      final historyId = await history.start(folder.path);
      var folderFound = 0, folderAdded = 0, folderErrors = 0;

      yield ScanProgress(stage: ScanStage.listing, folderPath: folder.path);
      final FileListing listing;
      try {
        listing = await fileSystem.listFiles(
          folder.path,
          recursive: folder.recursive,
        );
      } catch (e) {
        // Pasta removida ou sem permissão: registra a falha, fecha o
        // histórico dessa pasta e segue para as demais (RF-003).
        issues.add(ScanIssue(folder.path, _describe(e)));
        await history.finish(
          historyId,
          filesFound: 0,
          comicsAdded: 0,
          errorsCount: 1,
          status: ProcessStatus.failed,
        );
        continue;
      }
      issues.addAll(listing.issues);
      folderErrors += listing.issues.length;

      final candidates = planScanCandidates(folder.path, listing.files);
      folderFound = candidates.length;
      found += candidates.length;

      for (var i = 0; i < candidates.length; i++) {
        if (cancel.isCancelled) break;
        final c = candidates[i];
        yield ScanProgress(
          stage: ScanStage.processing,
          folderPath: folder.path,
          processed: i,
          total: candidates.length,
          currentPath: c.path,
        );
        try {
          final result = await _importer.import(c, libraryFolderId: folder.id);
          switch (result.outcome) {
            case ImportOutcome.added:
              added++;
              folderAdded++;
            case ImportOutcome.existing:
              existing++;
            case ImportOutcome.relinked:
              relinked++;
          }
        } catch (e) {
          // Um arquivo com problema não interrompe o processo (RF-003).
          issues.add(ScanIssue(c.path, _describe(e)));
          folderErrors++;
        }
      }

      foldersScanned++;
      await folders.markScanned(folder.id, _now());
      await history.finish(
        historyId,
        filesFound: folderFound,
        comicsAdded: folderAdded,
        errorsCount: folderErrors,
        status: cancel.isCancelled
            ? ProcessStatus.cancelled
            : folderErrors > 0
            ? ProcessStatus.completedWithErrors
            : ProcessStatus.completed,
      );
    }

    yield ScanCompleted(
      ScanSummary(
        foldersScanned: foldersScanned,
        found: found,
        added: added,
        alreadyInLibrary: existing,
        relinked: relinked,
        becameUnavailable: lost,
        becameAvailable: restored,
        issues: List.unmodifiable(issues),
        cancelled: cancel.isCancelled,
        duration: _now().difference(started),
      ),
    );
  }

  Future<(int lost, int restored)> _refreshAvailability() async {
    var lost = 0, restored = 0;
    for (final comic in await comics.getLocal()) {
      final exists = await fileSystem.exists(
        comic.sourcePath,
        type: comic.sourceType,
      );
      if (exists == comic.isAvailable) continue;
      await comics.setAvailable(comic.id, exists);
      exists ? restored++ : lost++;
    }
    return (lost, restored);
  }

  String _describe(Object e) {
    final text = e.toString();
    final i = text.indexOf(': ');
    return i > 0 && i < 40 ? text.substring(i + 2) : text;
  }
}
