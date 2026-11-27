import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/repositories/drift_organization_repositories.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DriftComicRepository comics;
  late int a, b, c;

  setUp(() async {
    db = createTestDatabase();
    comics = DriftComicRepository(db);
    a = await comics.insert(sampleDraft('Akira'));
    b = await comics.insert(sampleDraft('Berserk'));
    c = await comics.insert(sampleDraft('Claymore'));
  });
  tearDown(() => db.close());

  group('Coleções (RF-026)', () {
    test('criar, adicionar sem duplicar, reordenar e remover', () async {
      final repo = DriftCollectionRepository(db);
      final id = await repo.create('Favoritos dos anos 80');
      await repo.addComics(id, [b, a]);
      await repo.addComics(id, [a, c]); // `a` já está: ignorado
      expect((await repo.watchComics(id).first).map((x) => x.id), [b, a, c]);

      await repo.reorder(id, [c, b, a]);
      expect((await repo.watchComics(id).first).map((x) => x.id), [c, b, a]);

      await repo.removeComic(id, b);
      final col = (await repo.watchById(id).first)!;
      expect(col.comicCount, 2);
      expect(col.preview.first.id, c);
      expect(await repo.watchCollectionIdsOf(a).first, {id});
    });

    test('excluir coleção não exclui obras', () async {
      final repo = DriftCollectionRepository(db);
      final id = await repo.create('Temp');
      await repo.addComics(id, [a]);
      await repo.delete(id);
      expect(await repo.watchAll().first, isEmpty);
      expect(await comics.count(), 3);
    });

    test('excluir obra a remove da coleção', () async {
      final repo = DriftCollectionRepository(db);
      final id = await repo.create('X');
      await repo.addComics(id, [a, b]);
      await comics.delete(a);
      expect((await repo.watchById(id).first)!.comicCount, 1);
    });
  });

  group('Séries (RF-027)', () {
    test('ensure ignora caixa; contagem e limpeza de séries vazias', () async {
      final repo = DriftSeriesRepository(db);
      final s1 = await repo.ensure('Berserk');
      expect(await repo.ensure('berserk '), s1);
      final s2 = await repo.ensure('Vazia');

      final comic = (await comics.getById(b))!;
      await comics.update(comic.copyWith(seriesId: s1, seriesNumber: 1));
      final all = await repo.watchAll().first;
      expect(all.firstWhere((s) => s.id == s1).comicCount, 1);
      expect(all.firstWhere((s) => s.id == s2).comicCount, 0);

      await repo.deleteEmpty();
      expect((await repo.watchAll().first).map((s) => s.id), [s1]);

      await repo.rename(s1, 'Berserk Deluxe');
      expect((await repo.watchById(s1).first)!.name, 'Berserk Deluxe');
    });
  });

  group('Marcadores (RF-028)', () {
    test('criar, editar, listar por página e excluir', () async {
      final repo = DriftBookmarkRepository(db);
      final m1 = await repo.add(a, 9, note: 'cena boa');
      await repo.add(a, 2);
      await repo.add(b, 1);
      var list = await repo.watchForComic(a).first;
      expect(list.map((x) => x.page), [2, 9]);

      await repo.update(m1, title: 'Luta', note: 'revisar');
      list = await repo.watchForComic(a).first;
      expect(list.last.title, 'Luta');
      expect(list.last.note, 'revisar');

      await repo.delete(m1);
      expect(await repo.watchForComic(a).first, hasLength(1));
    });
  });

  group('Recortes (RF-029)', () {
    test('excluir remove o registro e o arquivo', () async {
      final repo = DriftCropRepository(db);
      final dir = await Directory.systemTemp.createTemp('komi_crop');
      final file = await File('${dir.path}/r.png').writeAsBytes([1, 2, 3]);
      await repo.add(a, 4, file.path);
      final crop = (await repo.getForComic(a)).single;
      expect(crop.page, 4);
      await repo.delete(crop);
      expect(await repo.watchAll().first, isEmpty);
      expect(await file.exists(), isFalse);
      await dir.delete(recursive: true);
    });
  });

  group('Histórico (RF-025)', () {
    test(
      'uma entrada por obra, mais recente primeiro; limpar preserva progresso',
      () async {
        Future<void> open(int id, DateTime at) => db
            .into(db.readingHistory)
            .insert(
              ReadingHistoryCompanion.insert(comicId: id, openedAt: Value(at)),
            );
        await open(a, DateTime(2026, 11, 1));
        await open(b, DateTime(2026, 11, 2));
        await open(a, DateTime(2026, 11, 3));
        await db
            .into(db.readingProgressTable)
            .insert(
              ReadingProgressTableCompanion.insert(
                comicId: a,
                currentPage: const Value(5),
              ),
            );

        final repo = DriftHistoryRepository(db);
        final list = await repo.watchRecent().first;
        expect(list.map((e) => e.comic.id), [a, b]);
        expect(list.first.openedAt, DateTime(2026, 11, 3));
        expect(list.first.currentPage, 5);

        await repo.removeComic(b);
        expect((await repo.watchRecent().first).map((e) => e.comic.id), [a]);

        await repo.clear();
        expect(await repo.watchRecent().first, isEmpty);
        expect(await db.select(db.readingProgressTable).get(), hasLength(1));
      },
    );
  });
}
