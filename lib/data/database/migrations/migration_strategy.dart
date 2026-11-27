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
      await _upgrade(m, from, to);
    },
    beforeOpen: (details) async {
      await db.customStatement('PRAGMA foreign_keys = ON');
      await seedDefaults(db);
    },
  );
}

Future<void> _upgrade(Migrator m, int from, int to) async {
  // Nenhuma migração ainda: o esquema está na versão 1.
  // Exemplo futuro:
  // if (from < 2) await m.addColumn(db.comics, db.comics.language);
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
