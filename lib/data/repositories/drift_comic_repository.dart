import 'package:drift/drift.dart';

import '../../domain/entities/comic.dart';
import '../../domain/enums/source_type.dart';
import '../../domain/repositories/comic_repository.dart';
import '../database/app_database.dart';
import '../models/mappers.dart';

class DriftComicRepository implements ComicRepository {
  DriftComicRepository(this._db);

  final AppDatabase _db;

  $ComicsTable get _t => _db.comics;

  @override
  Stream<List<Comic>> watchAll() {
    final q = _db.select(_t)
      ..orderBy([(c) => OrderingTerm.asc(c.title.collate(Collate.noCase))]);
    return q.map((r) => r.toEntity()).watch();
  }

  @override
  Stream<List<Comic>> watchRecentlyAdded({int limit = 20}) {
    final q = _db.select(_t)
      ..orderBy([
        (c) => OrderingTerm.desc(c.createdAt),
        (c) => OrderingTerm.desc(c.id),
      ])
      ..limit(limit);
    return q.map((r) => r.toEntity()).watch();
  }

  @override
  Stream<List<Comic>> watchFavorites() {
    final q = _db.select(_t)
      ..where((c) => c.isFavorite.equals(true))
      ..orderBy([(c) => OrderingTerm.asc(c.title.collate(Collate.noCase))]);
    return q.map((r) => r.toEntity()).watch();
  }

  @override
  Stream<Comic?> watchById(int id) =>
      (_db.select(_t)..where((c) => c.id.equals(id)))
          .map((r) => r.toEntity())
          .watchSingleOrNull();

  @override
  Future<Comic?> getById(int id) => (_db.select(
    _t,
  )..where((c) => c.id.equals(id))).map((r) => r.toEntity()).getSingleOrNull();

  @override
  Future<Comic?> findBySourceIdentifier(String sourceIdentifier) =>
      (_db.select(_t)
            ..where((c) => c.sourceIdentifier.equals(sourceIdentifier)))
          .map((r) => r.toEntity())
          .getSingleOrNull();

  @override
  Future<List<Comic>> findByFingerprint(String fingerprint) =>
      (_db.select(_t)..where((c) => c.fingerprint.equals(fingerprint)))
          .map((r) => r.toEntity())
          .get();

  @override
  Future<int> count() async {
    final countExp = _t.id.count();
    final q = _db.selectOnly(_t)..addColumns([countExp]);
    return (await q.getSingle()).read(countExp) ?? 0;
  }

  @override
  Future<List<Comic>> getLocal() =>
      (_db.select(_t)..where(
            (c) =>
                c.sourceType.equals(SourceType.drive.name).not() &
                c.sourceType.equals(SourceType.web.name).not(),
          ))
          .map((r) => r.toEntity())
          .get();

  @override
  Future<int> insert(ComicDraft d) => _db
      .into(_t)
      .insert(
        ComicsCompanion.insert(
          title: d.title,
          sourceType: d.sourceType,
          sourcePath: d.sourcePath,
          sourceIdentifier: d.sourceIdentifier,
          originalTitle: Value(d.originalTitle),
          description: Value(d.description),
          coverPath: Value(d.coverPath),
          fingerprint: Value(d.fingerprint),
          seriesId: Value(d.seriesId),
          seriesNumber: Value(d.seriesNumber),
          libraryFolderId: Value(d.libraryFolderId),
          author: Value(d.author),
          artist: Value(d.artist),
          publisher: Value(d.publisher),
          genre: Value(d.genre),
          pageCount: Value(d.pageCount),
        ),
      );

  @override
  Future<void> update(Comic c) async {
    await (_db.update(_t)..where((t) => t.id.equals(c.id))).write(
      ComicsCompanion(
        title: Value(c.title),
        originalTitle: Value(c.originalTitle),
        description: Value(c.description),
        coverPath: Value(c.coverPath),
        sourceType: Value(c.sourceType),
        sourcePath: Value(c.sourcePath),
        sourceIdentifier: Value(c.sourceIdentifier),
        fingerprint: Value(c.fingerprint),
        seriesId: Value(c.seriesId),
        seriesNumber: Value(c.seriesNumber),
        libraryFolderId: Value(c.libraryFolderId),
        author: Value(c.author),
        artist: Value(c.artist),
        publisher: Value(c.publisher),
        genre: Value(c.genre),
        pageCount: Value(c.pageCount),
        isFavorite: Value(c.isFavorite),
        isReadLater: Value(c.isReadLater),
        isAvailable: Value(c.isAvailable),
        isCompleted: Value(c.isCompleted),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _patch(int id, ComicsCompanion companion) async {
    await (_db.update(_t)..where((t) => t.id.equals(id))).write(
      companion.copyWith(updatedAt: Value(DateTime.now())),
    );
  }

  @override
  Future<void> setFavorite(int id, bool value) =>
      _patch(id, ComicsCompanion(isFavorite: Value(value)));

  @override
  Future<void> setReadLater(int id, bool value) =>
      _patch(id, ComicsCompanion(isReadLater: Value(value)));

  @override
  Future<void> setCompleted(int id, bool value) =>
      _patch(id, ComicsCompanion(isCompleted: Value(value)));

  @override
  Future<void> setAvailable(int id, bool value) =>
      _patch(id, ComicsCompanion(isAvailable: Value(value)));

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_t)..where((t) => t.id.equals(id))).go();
  }
}
