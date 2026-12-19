import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_reading_progress_repository.dart';
import 'package:komi/data/sync/sync_store.dart';

import '../database/test_database.dart';

void main() {
  test('dois aparelhos: obra nova chega indisponível, favorito e progresso mesclam', () async {
    final a = createTestDatabase();
    final b = createTestDatabase();
    final comicsA = DriftComicRepository(a);
    final id = await comicsA.insert(sampleDraft('Akira', fingerprint: 'fp1'));
    await a
        .into(a.readingProgressTable)
        .insert(
          ReadingProgressTableCompanion.insert(
            comicId: id,
            currentPage: const Value(5),
            highestPage: const Value(12),
          ),
        );

    // Aparelho B já tem a mesma obra (mesmo fingerprint), mas leu menos.
    final comicsB = DriftComicRepository(b);
    final idB = await comicsB.insert(sampleDraft('Akira', fingerprint: 'fp1'));
    await b
        .into(b.readingProgressTable)
        .insert(
          ReadingProgressTableCompanion.insert(
            comicId: idB,
            currentPage: const Value(2),
            highestPage: const Value(3),
          ),
        );

    // O favorito é a edição mais recente, então vence a obra do aparelho B.
    await comicsA.setFavorite(id, true);
    // O banco guarda segundos; deixa claro que a edição do B é a mais antiga.
    await b.customStatement('UPDATE comics SET updated_at = 1577836800');
    await SyncStore(b).apply([await SyncStore(a).build('A')]);

    final comics = await b.select(b.comics).get();
    expect(comics, hasLength(1)); // casou por fingerprint, sem duplicar
    expect(comics.single.isFavorite, isTrue);
    final p = await b.select(b.readingProgressTable).getSingle();
    expect(p.highestPage, 12);

    // Obra que B não tem entra como indisponível.
    await comicsA.insert(sampleDraft('Berserk', fingerprint: 'fp2'));
    await SyncStore(b).apply([await SyncStore(a).build('A')]);
    final all = await b.select(b.comics).get();
    expect(all, hasLength(2));
    expect(all.firstWhere((c) => c.title == 'Berserk').isAvailable, isFalse);

    // Aplicar de novo não muda nada (idempotente).
    await SyncStore(b).apply([await SyncStore(a).build('A')]);
    expect(await b.select(b.comics).get(), hasLength(2));
    await a.close();
    await b.close();
  });
}
