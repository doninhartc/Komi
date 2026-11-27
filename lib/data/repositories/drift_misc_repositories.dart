import 'package:drift/drift.dart';

import '../../domain/enums/enums.dart';
import '../../domain/repositories/preferences_repository.dart';
import '../../domain/repositories/scan_ports.dart';
import '../database/app_database.dart';

class DriftSeriesRepository implements SeriesRepository {
  DriftSeriesRepository(this._db);
  final AppDatabase _db;

  @override
  Future<int> ensure(String name) async {
    final trimmed = name.trim();
    final found =
        await (_db.select(_db.seriesTable)
              ..where((s) => s.name.collate(Collate.noCase).equals(trimmed)))
            .getSingleOrNull();
    if (found != null) return found.id;
    return _db
        .into(_db.seriesTable)
        .insert(SeriesTableCompanion.insert(name: trimmed));
  }
}

class DriftScanHistoryRepository implements ScanHistoryRepository {
  DriftScanHistoryRepository(this._db);
  final AppDatabase _db;

  @override
  Future<int> start(String rootPath) => _db
      .into(_db.scanHistory)
      .insert(
        ScanHistoryCompanion.insert(
          rootPath: rootPath,
          status: ProcessStatus.running,
        ),
      );

  @override
  Future<void> finish(
    int id, {
    required int filesFound,
    required int comicsAdded,
    required int errorsCount,
    required ProcessStatus status,
  }) async {
    await (_db.update(_db.scanHistory)..where((h) => h.id.equals(id))).write(
      ScanHistoryCompanion(
        finishedAt: Value(DateTime.now()),
        filesFound: Value(filesFound),
        comicsAdded: Value(comicsAdded),
        errorsCount: Value(errorsCount),
        status: Value(status),
      ),
    );
  }
}

class DriftPreferencesRepository implements PreferencesRepository {
  DriftPreferencesRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$AppPreferencesTable, AppPreferenceRow> _byKey(
    String key,
  ) => _db.select(_db.appPreferences)..where((p) => p.key.equals(key));

  @override
  Future<String?> get(String key) async =>
      (await _byKey(key).getSingleOrNull())?.value;

  @override
  Stream<String?> watch(String key) =>
      _byKey(key).watchSingleOrNull().map((r) => r?.value);

  @override
  Future<void> set(String key, String value) async {
    await _db
        .into(_db.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(key: key, value: value),
        );
  }
}
