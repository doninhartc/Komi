import 'package:drift/drift.dart';

import '../../../domain/enums/enums.dart';
import '../app_database.dart';

/// Id fixo da linha única de [ReaderSettingsTable].
const kSettingsRowId = 1;

/// Estratégia de migração versionada (seção 15, RNF-002).
///
/// Para cada nova versão do esquema:
/// 1. altere as tabelas e incremente `schemaVersion`;
/// 2. rode `dart run drift_dev make-migrations` para gerar o snapshot e os
///    testes de migração;
/// 3. adicione o passo `from N to N+1` em [_upgrade] sem apagar dados.
MigrationStrategy buildMigrationStrategy(AppDatabase db) {
  return MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      await _upgrade(db, m, from, to);
    },
    beforeOpen: (details) async {
      await db.customStatement('PRAGMA foreign_keys = ON');
      await seedDefaults(db);
    },
  );
}

Future<void> _upgrade(AppDatabase db, Migrator m, int from, int to) async {
  // v1 → v2: preferências gerais chave-valor.
  if (from < 2 && to >= 2) {
    await m.createTable(db.appPreferences);
  }
  // v2 → v3: ids estáveis para sincronização opcional e conta Google.
  if (from < 3 && to >= 3) {
    await m.addColumn(db.seriesTable, db.seriesTable.syncId);
    await m.addColumn(db.comics, db.comics.syncId);
    await m.addColumn(db.collections, db.collections.syncId);
    await m.addColumn(db.bookmarks, db.bookmarks.syncId);
    for (final t in ['series', 'comics', 'collections', 'bookmarks']) {
      await db.customStatement(
        'UPDATE $t SET sync_id = lower(hex(randomblob(16))) WHERE sync_id IS NULL',
      );
    }
    await m.createTable(db.account);
    await m.createTable(db.driveLinks);
  }
}

/// Garante a existência das preferências padrão. Idempotente.
Future<void> seedDefaults(AppDatabase db) async {
  await db
      .into(db.readerSettingsTable)
      .insert(
        ReaderSettingsTableCompanion.insert(
          id: const Value(kSettingsRowId),
          readingDirection: ReadingDirection.ltr,
          pageMode: PageMode.single,
          fitMode: FitMode.page,
          bubbleZoomMode: BubbleZoomMode.auto,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  for (final category in BubbleCategory.values) {
    await db
        .into(db.bubbleZoomCategories)
        .insert(
          BubbleZoomCategoriesCompanion.insert(
            settingsId: kSettingsRowId,
            category: category,
            isEnabled: Value(category.enabledByDefault),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
