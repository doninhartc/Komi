import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_reading_progress_repository.dart';
import 'package:komi/data/sync/sync_store.dart';

import '../database/test_database.dart';

void main() {
  exclusoesEColecoes();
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

void exclusoesEColecoes() {
  test(
    'coleção chega com as obras e exclusão de marcador/coleção se propaga',
    () async {
      final a = createTestDatabase();
      final b = createTestDatabase();
      final id = await DriftComicRepository(a)
          .insert(sampleDraft('Akira', fingerprint: 'fp'));
      await a
          .into(a.bookmarks)
          .insert(BookmarksCompanion.insert(comicId: id, pageNumber: 3));
      final col = await a
          .into(a.collections)
          .insert(CollectionsCompanion.insert(name: 'Clássicos'));
      await a
          .into(a.collectionComics)
          .insert(
            CollectionComicsCompanion.insert(collectionId: col, comicId: id),
          );
      // Gatilho: mexer nas obras da coleção atualiza a data da coleção.
      expect((await a.select(a.collections).getSingle()).updatedAt, isNotNull);

      await SyncStore(b).apply([await SyncStore(a).build('A')]);
      expect((await b.select(b.collections).getSingle()).name, 'Clássicos');
      expect(await b.select(b.collectionComics).get(), hasLength(1));
      expect(await b.select(b.bookmarks).get(), hasLength(1));
      // Aplicar não gera tombstone nem altera datas locais.
      expect(await b.select(b.syncTombstones).get(), isEmpty);

      // A apaga o marcador e a coleção; B recebe as exclusões.
      await b.customStatement('UPDATE bookmarks SET updated_at = 1577836800');
      await b.customStatement('UPDATE collections SET updated_at = 1577836800');
      await a.delete(a.bookmarks).go();
      await a.delete(a.collections).go();
      expect(await a.select(a.syncTombstones).get(), hasLength(2));
      await SyncStore(b).apply([await SyncStore(a).build('A')]);
      expect(await b.select(b.bookmarks).get(), isEmpty);
      expect(await b.select(b.collections).get(), isEmpty);

      // Item recriado depois da exclusão não é apagado de novo (sem ressuscitar
      // o excluído: o snapshot antigo de A não o traz de volta).
      await SyncStore(b).apply([await SyncStore(a).build('A')]);
      expect(await b.select(b.collections).get(), isEmpty);
      await a.close();
      await b.close();
    },
  );
}
