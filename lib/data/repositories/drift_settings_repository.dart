import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';

import '../../domain/entities/reader_settings.dart';
import '../../domain/enums/enums.dart';
import '../../domain/repositories/settings_repository.dart';
import '../database/app_database.dart';
import '../database/migrations/migration_strategy.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$ReaderSettingsTableTable, ReaderSettingsRow>
  get _row =>
      _db.select(_db.readerSettingsTable)
        ..where((s) => s.id.equals(kSettingsRowId));

  SimpleSelectStatement<$BubbleZoomCategoriesTable, BubbleZoomCategoryRow>
  get _categories =>
      _db.select(_db.bubbleZoomCategories)
        ..where((c) => c.settingsId.equals(kSettingsRowId));

  @override
  Stream<ReaderSettings> watch() => Rx.combineLatest2(
    _row.watchSingleOrNull(),
    _categories.watch(),
    _compose,
  );

  @override
  Future<ReaderSettings> get() async =>
      _compose(await _row.getSingleOrNull(), await _categories.get());

  ReaderSettings _compose(
    ReaderSettingsRow? row,
    List<BubbleZoomCategoryRow> categories,
  ) {
    if (row == null) return const ReaderSettings();
    return ReaderSettings(
      readingDirection: row.readingDirection,
      pageMode: row.pageMode,
      fitMode: row.fitMode,
      volumeKeysEnabled: row.volumeKeysEnabled,
      bubbleZoomEnabled: row.bubbleZoomEnabled,
      bubbleZoomMode: row.bubbleZoomMode,
      bubbleZoomSpeed: row.bubbleZoomSpeed,
      enabledCategories: {
        for (final c in categories)
          if (c.isEnabled) c.category,
      },
    );
  }

  @override
  Future<void> save(ReaderSettings s) {
    return _db.transaction(() async {
      await _db
          .into(_db.readerSettingsTable)
          .insertOnConflictUpdate(
            ReaderSettingsTableCompanion.insert(
              id: const Value(kSettingsRowId),
              readingDirection: s.readingDirection,
              pageMode: s.pageMode,
              fitMode: s.fitMode,
              bubbleZoomMode: s.bubbleZoomMode,
              volumeKeysEnabled: Value(s.volumeKeysEnabled),
              bubbleZoomEnabled: Value(s.bubbleZoomEnabled),
              bubbleZoomSpeed: Value(s.bubbleZoomSpeed),
              updatedAt: Value(DateTime.now()),
            ),
          );
      for (final category in BubbleCategory.values) {
        await _db
            .into(_db.bubbleZoomCategories)
            .insert(
              BubbleZoomCategoriesCompanion.insert(
                settingsId: kSettingsRowId,
                category: category,
                isEnabled: Value(s.enabledCategories.contains(category)),
              ),
              onConflict: DoUpdate(
                (_) => BubbleZoomCategoriesCompanion(
                  isEnabled: Value(s.enabledCategories.contains(category)),
                ),
                target: [
                  _db.bubbleZoomCategories.settingsId,
                  _db.bubbleZoomCategories.category,
                ],
              ),
            );
      }
    });
  }
}
