import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/features/home/application/home_providers.dart';
import 'package:komi/features/library/application/library_providers.dart';

import '../database/test_database.dart';

void main() {
  test(
    'Top 10 ordena por aberturas e "novo volume" exige série já começada',
    () async {
      final db = createTestDatabase();
      final repo = DriftComicRepository(db);
      final a = await repo.insert(sampleDraft('A'));
      final b = await repo.insert(sampleDraft('B'));
      final v1 = await repo.insert(sampleDraft('Vol 1'));
      final v2 = await repo.insert(sampleDraft('Vol 2'));
      final sid = await db
          .into(db.seriesTable)
          .insert(SeriesTableCompanion.insert(name: 'Série'));
      await db.customStatement(
        'UPDATE comics SET series_id = $sid WHERE id IN ($v1, $v2)',
      );
      await db
          .into(db.readingProgressTable)
          .insert(
            ReadingProgressTableCompanion.insert(
              comicId: v1,
              lastReadAt: Value(DateTime.now()),
            ),
          );
      for (final id in [a, b, b]) {
        await db
            .into(db.readingHistory)
            .insert(ReadingHistoryCompanion.insert(comicId: id));
      }

      final c = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      c.listen(allComicsProvider, (_, _) {});
      c.listen(progressMapProvider, (_, _) {});
      final sub = c.listen(topReadProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(sub.read().value!.map((e) => e.id), [b, a]);
      expect(c.read(newVolumeIdsProvider), {v2}); // v1 já foi lido, v2 é novo
      await db.close();
    },
  );
}
