// Testes de migração (RNF-002: migrações preservam os dados existentes).
// Base gerada por `dart run drift_dev make-migrations`; adicione um teste de
// dados para cada nova versão do esquema.
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('migração de esquema', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('de v$fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('para v$toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('v1 → v2 preserva obras, progresso e configurações', () async {
    final schema = await verifier.schemaAt(1);

    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      'INSERT INTO comics (title, source_type, source_path, source_identifier, '
      "is_favorite) VALUES ('Akira', 'localCbz', '/a.cbz', 'local:/a.cbz', 1)",
    );
    await old.customStatement(
      'INSERT INTO reading_progress (comic_id, current_page, highest_page) '
      'VALUES (1, 7, 9)',
    );
    await old.customStatement(
      'INSERT INTO reader_settings (id, reading_direction, page_mode, fit_mode, '
      "bubble_zoom_mode) VALUES (1, 'rtl', 'double', 'width', 'manual')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);

    final comic = await db.select(db.comics).getSingle();
    expect(comic.title, 'Akira');
    expect(comic.isFavorite, isTrue);

    final progress = await db.select(db.readingProgressTable).getSingle();
    expect(progress.currentPage, 7);
    expect(progress.highestPage, 9);

    final settings = await db.select(db.readerSettingsTable).getSingle();
    expect(settings.readingDirection.name, 'rtl');

    await db
        .into(db.appPreferences)
        .insert(AppPreferencesCompanion.insert(key: 'k', value: 'v'));
    expect(await db.select(db.appPreferences).get(), hasLength(1));
    await db.close();
  });

  test('v2 → v3 dá sync_id único às obras e preserva os dados', () async {
    final schema = await verifier.schemaAt(2);
    final old = v2.DatabaseAtV2(schema.newConnection());
    await old.customStatement(
      'INSERT INTO comics (title, source_type, source_path, source_identifier) '
      "VALUES ('A', 'localCbz', '/a.cbz', 'l:a'), ('B', 'localCbz', '/b.cbz', 'l:b')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);
    final comics = await db.select(db.comics).get();
    expect(comics.map((c) => c.title), ['A', 'B']);
    expect(comics.map((c) => c.syncId?.length), [32, 32]);
    expect({for (final c in comics) c.syncId}, hasLength(2));
    await db.close();
  });
}
