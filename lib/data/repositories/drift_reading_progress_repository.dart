import 'package:drift/drift.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/repositories/reading_progress_repository.dart';
import '../database/app_database.dart';
import '../models/mappers.dart';

class DriftReadingProgressRepository implements ReadingProgressRepository {
  DriftReadingProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ReadingProgress?> get(int comicId) =>
      (_db.select(_db.readingProgressTable)
            ..where((p) => p.comicId.equals(comicId)))
          .map((r) => r.toEntity())
          .getSingleOrNull();

  @override
  Stream<ReadingProgress?> watch(int comicId) =>
      (_db.select(_db.readingProgressTable)
            ..where((p) => p.comicId.equals(comicId)))
          .map((r) => r.toEntity())
          .watchSingleOrNull();

  @override
  Stream<List<ReadingProgress>> watchAll() =>
      _db.select(_db.readingProgressTable).map((r) => r.toEntity()).watch();

  @override
  Stream<List<ReadingProgress>> watchRecent({int limit = 20}) {
    final q = _db.select(_db.readingProgressTable)
      ..where((p) => p.lastReadAt.isNotNull())
      ..orderBy([(p) => OrderingTerm.desc(p.lastReadAt)])
      ..limit(limit);
    return q.map((r) => r.toEntity()).watch();
  }

  @override
  Future<void> save(ReadingProgress p) {
    return _db.transaction(() async {
      final now = DateTime.now();
      await _db
          .into(_db.readingProgressTable)
          .insert(
            ReadingProgressTableCompanion.insert(
              comicId: p.comicId,
              currentPage: Value(p.currentPage),
              highestPage: Value(p.highestPage),
              progressPercent: Value(p.progressPercent),
              zoomScale: Value(p.zoomScale),
              panX: Value(p.panX),
              panY: Value(p.panY),
              lastReadAt: Value(p.lastReadAt),
              updatedAt: Value(now),
            ),
            onConflict: DoUpdate(
              (_) => ReadingProgressTableCompanion(
                currentPage: Value(p.currentPage),
                highestPage: Value(p.highestPage),
                progressPercent: Value(p.progressPercent),
                zoomScale: Value(p.zoomScale),
                panX: Value(p.panX),
                panY: Value(p.panY),
                lastReadAt: Value(p.lastReadAt),
                updatedAt: Value(now),
              ),
              target: [_db.readingProgressTable.comicId],
            ),
          );

      await _db
          .into(_db.readingStateHistory)
          .insert(
            ReadingStateHistoryCompanion.insert(
              comicId: p.comicId,
              page: p.currentPage,
              zoomScale: Value(p.zoomScale),
              panX: Value(p.panX),
              panY: Value(p.panY),
              savedAt: Value(now),
            ),
          );
      await _trimHistory(p.comicId);
    });
  }

  /// Mantém apenas os [AppConstants.maxStateHistoryPerComic] estados mais
  /// recentes de cada obra.
  Future<void> _trimHistory(int comicId) async {
    await _db.customUpdate(
      'DELETE FROM reading_state_history WHERE comic_id = ? AND id NOT IN '
      '(SELECT id FROM reading_state_history WHERE comic_id = ? '
      'ORDER BY saved_at DESC, id DESC LIMIT ?)',
      variables: [
        Variable.withInt(comicId),
        Variable.withInt(comicId),
        Variable.withInt(AppConstants.maxStateHistoryPerComic),
      ],
      updates: {_db.readingStateHistory},
      updateKind: UpdateKind.delete,
    );
  }

  @override
  Future<List<ReadingStateSnapshot>> stateHistory(
    int comicId, {
    int limit = AppConstants.maxStateHistoryPerComic,
  }) {
    final q = _db.select(_db.readingStateHistory)
      ..where((h) => h.comicId.equals(comicId))
      ..orderBy([
        (h) => OrderingTerm.desc(h.savedAt),
        (h) => OrderingTerm.desc(h.id),
      ])
      ..limit(limit);
    return q.map((r) => r.toEntity()).get();
  }

  @override
  Future<void> invalidateSnapshot(int snapshotId) async {
    await (_db.update(_db.readingStateHistory)
          ..where((h) => h.id.equals(snapshotId)))
        .write(const ReadingStateHistoryCompanion(isValid: Value(false)));
  }

  @override
  Future<PageViewState?> getPageState(int comicId, int page) =>
      (_db.select(_db.pageViewStates)
            ..where((s) => s.comicId.equals(comicId) & s.page.equals(page)))
          .map((r) => r.toEntity())
          .getSingleOrNull();

  @override
  Future<void> savePageState(PageViewState s) async {
    await _db
        .into(_db.pageViewStates)
        .insertOnConflictUpdate(
          PageViewStatesCompanion.insert(
            comicId: s.comicId,
            page: s.page,
            zoomScale: Value(s.zoomScale),
            panX: Value(s.panX),
            panY: Value(s.panY),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  @override
  Future<void> recordOpening(int comicId) async {
    await _db
        .into(_db.readingHistory)
        .insert(ReadingHistoryCompanion.insert(comicId: comicId));
  }
}
