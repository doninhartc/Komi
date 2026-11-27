import 'package:drift/drift.dart';

import '../../domain/entities/organization.dart';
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

  Stream<List<SeriesSummary>> _watch({int? id}) {
    final count = _db.comics.id.count();
    final q =
        _db.select(_db.seriesTable).join([
            leftOuterJoin(
              _db.comics,
              _db.comics.seriesId.equalsExp(_db.seriesTable.id),
            ),
          ])
          ..addColumns([count])
          ..groupBy([_db.seriesTable.id])
          ..orderBy([
            OrderingTerm.asc(_db.seriesTable.name.collate(Collate.noCase)),
          ]);
    if (id != null) q.where(_db.seriesTable.id.equals(id));
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          SeriesSummary(
            id: r.readTable(_db.seriesTable).id,
            name: r.readTable(_db.seriesTable).name,
            description: r.readTable(_db.seriesTable).description,
            comicCount: r.read(count) ?? 0,
          ),
      ],
    );
  }

  @override
  Stream<List<SeriesSummary>> watchAll() => _watch();

  @override
  Stream<SeriesSummary?> watchById(int id) =>
      _watch(id: id).map((l) => l.isEmpty ? null : l.single);

  @override
  Future<void> rename(int id, String name) async {
    await (_db.update(_db.seriesTable)..where((s) => s.id.equals(id))).write(
      SeriesTableCompanion(name: Value(name.trim())),
    );
  }

  @override
  Future<void> deleteEmpty() async {
    // customUpdate (e não customStatement) para notificar as consultas
    // reativas de que `series` mudou.
    await _db.customUpdate(
      'DELETE FROM series WHERE id NOT IN '
      '(SELECT series_id FROM comics WHERE series_id IS NOT NULL)',
      updates: {_db.seriesTable},
      updateKind: UpdateKind.delete,
    );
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
