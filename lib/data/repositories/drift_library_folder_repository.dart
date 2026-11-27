import 'package:drift/drift.dart';

import '../../domain/entities/library_folder.dart';
import '../../domain/repositories/library_folder_repository.dart';
import '../database/app_database.dart';
import '../models/mappers.dart';

class DriftLibraryFolderRepository implements LibraryFolderRepository {
  DriftLibraryFolderRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$LibraryFoldersTable, LibraryFolderRow> get _all =>
      _db.select(_db.libraryFolders)
        ..orderBy([(f) => OrderingTerm.asc(f.path)]);

  @override
  Stream<List<LibraryFolder>> watchAll() =>
      _all.map((r) => r.toEntity()).watch();

  @override
  Future<List<LibraryFolder>> getAll() => _all.map((r) => r.toEntity()).get();

  @override
  Future<int> add(String path, {bool recursive = true}) async {
    final existing = await (_db.select(
      _db.libraryFolders,
    )..where((f) => f.path.equals(path))).getSingleOrNull();
    if (existing != null) return existing.id;
    return _db
        .into(_db.libraryFolders)
        .insert(
          LibraryFoldersCompanion.insert(
            path: path,
            recursive: Value(recursive),
          ),
        );
  }

  @override
  Future<void> setRecursive(int id, bool recursive) async {
    await (_db.update(_db.libraryFolders)..where((f) => f.id.equals(id))).write(
      LibraryFoldersCompanion(recursive: Value(recursive)),
    );
  }

  @override
  Future<void> markScanned(int id, DateTime when) async {
    await (_db.update(_db.libraryFolders)..where((f) => f.id.equals(id))).write(
      LibraryFoldersCompanion(lastScannedAt: Value(when)),
    );
  }

  @override
  Future<void> remove(int id) async {
    await (_db.delete(_db.libraryFolders)..where((f) => f.id.equals(id))).go();
  }
}
