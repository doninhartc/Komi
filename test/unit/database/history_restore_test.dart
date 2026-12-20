import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_organization_repositories.dart';

import 'test_database.dart';

void main() {
  test(
    'remover do histórico e desfazer devolve a obra com a data original',
    () async {
      final db = createTestDatabase();
      final id = await DriftComicRepository(db).insert(sampleDraft('Akira'));
      final repo = DriftHistoryRepository(db);
      final quando = DateTime.utc(2026, 12, 1, 10);
      await repo.restore(id, quando);
      expect((await repo.watchRecent().first).single.comic.id, id);

      await repo.removeComic(id);
      expect(await repo.watchRecent().first, isEmpty);

      await repo.restore(id, quando);
      final back = (await repo.watchRecent().first).single;
      expect(back.openedAt.toUtc(), quando);
      await db.close();
    },
  );
}
