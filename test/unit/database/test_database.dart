import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/domain/entities/comic.dart';
import 'package:komi/domain/enums/enums.dart';

AppDatabase createTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

ComicDraft sampleDraft(String name, {String? fingerprint}) => ComicDraft(
  title: name,
  sourceType: SourceType.localCbz,
  sourcePath: '/storage/emulated/0/Comics/$name.cbz',
  sourceIdentifier: 'local:/storage/emulated/0/Comics/$name.cbz',
  fingerprint: fingerprint,
  pageCount: 10,
);

/// Marca a boas-vindas como concluída, para testes que começam na tela inicial.
Future<void> markOnboardingDone(AppDatabase db) => db
    .into(db.appPreferences)
    .insert(AppPreferencesCompanion.insert(key: 'onboarding.done', value: '1'));
