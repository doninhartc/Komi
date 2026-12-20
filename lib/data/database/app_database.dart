import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/enums/enums.dart';
import 'migrations/migration_strategy.dart';
import 'sync_id.dart';
import 'tables/library_tables.dart';
import 'tables/reading_tables.dart';
import 'tables/system_tables.dart';

export 'tables/library_tables.dart';
export 'tables/reading_tables.dart';
export 'tables/system_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LibraryFolders,
    SeriesTable,
    Comics,
    Collections,
    CollectionComics,
    ReadingProgressTable,
    ReadingStateHistory,
    PageViewStates,
    ReadingHistory,
    Bookmarks,
    Crops,
    ReaderSettingsTable,
    BubbleZoomCategories,
    ScanHistory,
    BackupHistory,
    AppPreferences,
    Account,
    DriveLinks,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Construtor com executor explícito (usado nos testes com banco em memória).
  AppDatabase(super.executor);

  /// Banco persistente em `komi.sqlite` no diretório de documentos do app.
  AppDatabase.open() : super(driftDatabase(name: AppConstants.databaseName));

  /// Incrementar a cada alteração de modelo, adicionando o passo
  /// correspondente em `migrations/migration_strategy.dart` (diretriz 9).
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => buildMigrationStrategy(this);
}
