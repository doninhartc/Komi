import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/constants/app_constants.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_reading_progress_repository.dart';
import 'package:komi/domain/entities/reading_progress.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DriftReadingProgressRepository repo;
  late int comicId;

  ReadingProgress progressAt(int page) => ReadingProgress(
    comicId: comicId,
    currentPage: page,
    highestPage: page,
    progressPercent: page * 10.0,
    lastReadAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  setUp(() async {
    db = createTestDatabase();
    repo = DriftReadingProgressRepository(db);
    comicId = await DriftComicRepository(db).insert(sampleDraft('Akira'));
  });
  tearDown(() => db.close());

  test('save faz upsert: um único progresso por obra', () async {
    await repo.save(progressAt(1));
    await repo.save(progressAt(3));
    final rows = await db.select(db.readingProgressTable).get();
    expect(rows, hasLength(1));
    expect((await repo.get(comicId))!.currentPage, 3);
  });

  test(
    'cada save registra um snapshot, do mais recente ao mais antigo',
    () async {
      await repo.save(progressAt(1));
      await repo.save(progressAt(2));
      final history = await repo.stateHistory(comicId);
      expect(history.map((h) => h.page), [2, 1]);
      expect(history.every((h) => h.isValid), isTrue);
    },
  );

  test('histórico é limitado por obra', () async {
    for (var i = 0; i < AppConstants.maxStateHistoryPerComic + 5; i++) {
      await repo.save(progressAt(i));
    }
    final history = await repo.stateHistory(comicId, limit: 1000);
    expect(history, hasLength(AppConstants.maxStateHistoryPerComic));
    expect(history.first.page, AppConstants.maxStateHistoryPerComic + 4);
  });

  test('invalidateSnapshot marca o estado como inválido', () async {
    await repo.save(progressAt(5));
    final snap = (await repo.stateHistory(comicId)).single;
    await repo.invalidateSnapshot(snap.id);
    expect((await repo.stateHistory(comicId)).single.isValid, isFalse);
  });

  test('estado de zoom é persistido por página (RF-008)', () async {
    await repo.savePageState(
      PageViewState(
        comicId: comicId,
        page: 2,
        zoomScale: 2.5,
        panX: 10,
        panY: -20,
      ),
    );
    await repo.savePageState(
      PageViewState(comicId: comicId, page: 2, zoomScale: 3, panX: 0, panY: 0),
    );
    expect((await repo.getPageState(comicId, 2))!.zoomScale, 3);
    expect(await repo.getPageState(comicId, 3), isNull);
  });

  test('recordOpening registra o histórico de leitura', () async {
    await repo.recordOpening(comicId);
    await repo.recordOpening(comicId);
    expect(await db.select(db.readingHistory).get(), hasLength(2));
  });
}
