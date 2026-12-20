import 'dart:io';

import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';

import '../../domain/entities/comic.dart';
import '../../domain/entities/organization.dart';
import '../../domain/repositories/organization_repositories.dart';
import '../database/app_database.dart';
import '../models/mappers.dart';

class DriftCollectionRepository implements CollectionRepository {
  DriftCollectionRepository(this._db);
  final AppDatabase _db;

  /// Pares (coleção, obra) em ordem de posição.
  Stream<List<(int, Comic)>> _members() {
    final q = _db.select(_db.collectionComics).join([
      innerJoin(
        _db.comics,
        _db.comics.id.equalsExp(_db.collectionComics.comicId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.collectionComics.position)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (
            r.readTable(_db.collectionComics).collectionId,
            r.readTable(_db.comics).toEntity(),
          ),
      ],
    );
  }

  Stream<List<ComicCollection>> _watch({int? id}) {
    final q = _db.select(_db.collections)
      ..orderBy([(c) => OrderingTerm.asc(c.name.collate(Collate.noCase))]);
    if (id != null) q.where((c) => c.id.equals(id));
    return Rx.combineLatest2(q.watch(), _members(), (rows, members) {
      return [
        for (final c in rows)
          () {
            final comics = [
              for (final (cid, comic) in members)
                if (cid == c.id) comic,
            ];
            return ComicCollection(
              id: c.id,
              name: c.name,
              description: c.description,
              createdAt: c.createdAt,
              comicCount: comics.length,
              preview: comics.take(4).toList(),
            );
          }(),
      ];
    });
  }

  @override
  Stream<List<ComicCollection>> watchAll() => _watch();

  @override
  Stream<ComicCollection?> watchById(int id) =>
      _watch(id: id).map((l) => l.isEmpty ? null : l.single);

  @override
  Stream<List<Comic>> watchComics(int collectionId) {
    final q =
        _db.select(_db.collectionComics).join([
            innerJoin(
              _db.comics,
              _db.comics.id.equalsExp(_db.collectionComics.comicId),
            ),
          ])
          ..where(_db.collectionComics.collectionId.equals(collectionId))
          ..orderBy([OrderingTerm.asc(_db.collectionComics.position)]);
    return q.watch().map(
      (rows) => [for (final r in rows) r.readTable(_db.comics).toEntity()],
    );
  }

  @override
  Stream<Set<int>> watchCollectionIdsOf(int comicId) =>
      (_db.select(_db.collectionComics)
            ..where((c) => c.comicId.equals(comicId)))
          .watch()
          .map((rows) => {for (final r in rows) r.collectionId});

  @override
  Future<int> create(String name, {String? description}) => _db
      .into(_db.collections)
      .insert(
        CollectionsCompanion.insert(
          name: name.trim(),
          description: Value(description),
        ),
      );

  @override
  Future<void> update(
    int id, {
    required String name,
    String? description,
  }) async {
    await (_db.update(_db.collections)..where((c) => c.id.equals(id))).write(
      CollectionsCompanion(
        name: Value(name.trim()),
        description: Value(description),
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.collections)..where((c) => c.id.equals(id))).go();
  }

  @override
  Future<void> addComics(int collectionId, List<int> comicIds) {
    return _db.transaction(() async {
      final maxPos = _db.collectionComics.position.max();
      final row =
          await (_db.selectOnly(_db.collectionComics)
                ..addColumns([maxPos])
                ..where(_db.collectionComics.collectionId.equals(collectionId)))
              .getSingle();
      var next = (row.read(maxPos) ?? -1) + 1;
      for (final id in comicIds) {
        final inserted = await _db
            .into(_db.collectionComics)
            .insert(
              CollectionComicsCompanion.insert(
                collectionId: collectionId,
                comicId: id,
                position: Value(next),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        if (inserted != 0) next++;
      }
    });
  }

  @override
  Future<void> removeComic(int collectionId, int comicId) async {
    await (_db.delete(_db.collectionComics)..where(
          (c) =>
              c.collectionId.equals(collectionId) & c.comicId.equals(comicId),
        ))
        .go();
  }

  @override
  Future<void> reorder(int collectionId, List<int> comicIds) {
    return _db.transaction(() async {
      for (var i = 0; i < comicIds.length; i++) {
        await (_db.update(_db.collectionComics)..where(
              (c) =>
                  c.collectionId.equals(collectionId) &
                  c.comicId.equals(comicIds[i]),
            ))
            .write(CollectionComicsCompanion(position: Value(i)));
      }
    });
  }
}

class DriftBookmarkRepository implements BookmarkRepository {
  DriftBookmarkRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Bookmark>> watchForComic(int comicId) =>
      (_db.select(_db.bookmarks)
            ..where((b) => b.comicId.equals(comicId))
            ..orderBy([
              (b) => OrderingTerm.asc(b.pageNumber),
              (b) => OrderingTerm.asc(b.id),
            ]))
          .map(
            (r) => Bookmark(
              id: r.id,
              comicId: r.comicId,
              page: r.pageNumber,
              title: r.title,
              note: r.note,
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
          )
          .watch();

  @override
  Future<int> add(int comicId, int page, {String? title, String? note}) => _db
      .into(_db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          comicId: comicId,
          pageNumber: page,
          title: Value(title),
          note: Value(note),
        ),
      );

  @override
  Future<void> update(int id, {String? title, String? note}) async {
    await (_db.update(_db.bookmarks)..where((b) => b.id.equals(id))).write(
      BookmarksCompanion(
        title: Value(title),
        note: Value(note),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.bookmarks)..where((b) => b.id.equals(id))).go();
  }
}

class DriftCropRepository implements CropRepository {
  DriftCropRepository(this._db);
  final AppDatabase _db;

  PageCrop _map(CropRow r) => PageCrop(
    id: r.id,
    comicId: r.comicId,
    page: r.pageNumber,
    imagePath: r.imagePath,
    createdAt: r.createdAt,
  );

  @override
  Stream<List<PageCrop>> watchAll() =>
      (_db.select(_db.crops)..orderBy([
            (c) => OrderingTerm.desc(c.createdAt),
            (c) => OrderingTerm.desc(c.id),
          ]))
          .map(_map)
          .watch();

  SimpleSelectStatement<$CropsTable, CropRow> _forComic(int comicId) =>
      _db.select(_db.crops)
        ..where((c) => c.comicId.equals(comicId))
        ..orderBy([
          (c) => OrderingTerm.desc(c.createdAt),
          (c) => OrderingTerm.desc(c.id),
        ]);

  @override
  Stream<List<PageCrop>> watchForComic(int comicId) =>
      _forComic(comicId).map(_map).watch();

  @override
  Future<List<PageCrop>> getForComic(int comicId) =>
      _forComic(comicId).map(_map).get();

  @override
  Future<int> add(int comicId, int page, String imagePath) => _db
      .into(_db.crops)
      .insert(
        CropsCompanion.insert(
          comicId: comicId,
          pageNumber: page,
          imagePath: imagePath,
        ),
      );

  @override
  Future<void> delete(PageCrop crop) async {
    await (_db.delete(_db.crops)..where((c) => c.id.equals(crop.id))).go();
    final f = File(crop.imagePath);
    if (await f.exists()) await f.delete();
  }
}

class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<HistoryEntry>> watchRecent({int limit = 200}) {
    return _db
        .customSelect(
          'SELECT c.*, h.opened AS opened, p.current_page AS current_page_read '
          'FROM (SELECT comic_id, MAX(opened_at) AS opened FROM reading_history '
          'GROUP BY comic_id) h '
          'JOIN comics c ON c.id = h.comic_id '
          'LEFT JOIN reading_progress p ON p.comic_id = c.id '
          'ORDER BY h.opened DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
          readsFrom: {_db.readingHistory, _db.comics, _db.readingProgressTable},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              HistoryEntry(
                comic: _db.comics.map(r.data).toEntity(),
                openedAt: r.read<DateTime>('opened'),
                currentPage: r.readNullable<int>('current_page_read'),
              ),
          ],
        );
  }

  @override
  Future<void> removeComic(int comicId) async {
    await (_db.delete(
      _db.readingHistory,
    )..where((h) => h.comicId.equals(comicId))).go();
  }

  @override
  Future<void> restore(int comicId, DateTime openedAt) async {
    await _db
        .into(_db.readingHistory)
        .insert(
          ReadingHistoryCompanion.insert(
            comicId: comicId,
            openedAt: Value(openedAt),
          ),
        );
  }

  @override
  Future<void> clear() async {
    await _db.delete(_db.readingHistory).go();
  }
}
