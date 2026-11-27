import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/comic_repository.dart';
import '../domain/repositories/library_folder_repository.dart';
import '../domain/repositories/reading_progress_repository.dart';
import '../domain/repositories/settings_repository.dart';
import 'database/app_database.dart';
import 'repositories/drift_comic_repository.dart';
import 'repositories/drift_library_folder_repository.dart';
import 'repositories/drift_reading_progress_repository.dart';
import 'repositories/drift_settings_repository.dart';

/// Banco local. Nos testes, sobrescrever com `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final comicRepositoryProvider = Provider<ComicRepository>(
  (ref) => DriftComicRepository(ref.watch(appDatabaseProvider)),
);

final readingProgressRepositoryProvider = Provider<ReadingProgressRepository>(
  (ref) => DriftReadingProgressRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
);

final libraryFolderRepositoryProvider = Provider<LibraryFolderRepository>(
  (ref) => DriftLibraryFolderRepository(ref.watch(appDatabaseProvider)),
);
