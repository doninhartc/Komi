import '../../domain/entities/reading_progress.dart';
import '../../domain/reader/progress_rules.dart';
import '../../domain/reader/reader_models.dart';
import '../../domain/repositories/progress_tracker.dart';
import '../../domain/repositories/reading_progress_repository.dart';

/// Progresso de obras da biblioteca LOCAL (`reading_progress`).
class LocalProgressTracker implements ProgressTracker {
  LocalProgressTracker(this.comicId, this.repo, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final int comicId;
  final ReadingProgressRepository repo;
  final DateTime Function() _now;
  ReadingProgress? _last;

  @override
  Future<int> startPage(int pageCount) async {
    _last = await repo.get(comicId);
    final start = resolveStartPage(
      progress: _last,
      history: _last == null ? const [] : await repo.stateHistory(comicId),
      pageCount: pageCount,
    );
    for (final id in start.invalidSnapshotIds) {
      await repo.invalidateSnapshot(id);
    }
    return start.page;
  }

  @override
  Future<void> markOpened() => repo.recordOpening(comicId);

  @override
  Future<void> save({
    required List<int> visiblePages,
    required int pageCount,
    required PageTransform transform,
  }) async {
    if (visiblePages.isEmpty) return;
    final next = advanceProgress(
      comicId: comicId,
      previous: _last,
      visiblePages: visiblePages,
      pageCount: pageCount,
      now: _now(),
      zoomScale: transform.scale,
      panX: transform.dx,
      panY: transform.dy,
    );
    _last = next;
    await repo.save(next);
  }

  @override
  Future<PageTransform?> pageTransform(int page) async {
    final s = await repo.getPageState(comicId, page);
    return s == null
        ? null
        : PageTransform(scale: s.zoomScale, dx: s.panX, dy: s.panY);
  }

  @override
  Future<void> savePageTransform(int page, PageTransform t) =>
      repo.savePageState(
        PageViewState(
          comicId: comicId,
          page: page,
          zoomScale: t.scale,
          panX: t.dx,
          panY: t.dy,
        ),
      );
}
