import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:http/http.dart' as http;

import '../core/google/google_auth.dart';
import '../core/services/saf_service.dart';
import '../domain/usecases/organize_library.dart';
import '../domain/usecases/remove_comic.dart';
import 'datasources/local/local_organize_files.dart';
import 'online/mangadex_client.dart';
import 'online/showcase.dart';
import 'web/link_preview.dart';
import 'web/search_discovery.dart';
import 'web/web_shortcuts.dart';
import 'web/web_repository.dart';
import 'sync/drive_app_data.dart';
import 'sync/sync_service.dart';
import 'repositories/drift_account_repository.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/permissions/storage_permission.dart';
import '../core/services/system_service.dart';
import '../core/services/volume_keys.dart';
import '../domain/repositories/document_loader.dart';
import '../domain/repositories/organization_repositories.dart';
import '../domain/repositories/preferences_repository.dart';
import '../domain/repositories/scan_ports.dart';
import '../domain/usecases/comic_importer.dart';
import '../domain/usecases/relink_comic.dart';
import '../domain/usecases/scan_library.dart';
import 'datasources/local/cover_store.dart';
import 'datasources/local/crop_service.dart';
import 'datasources/local/extraction_cache.dart';
import 'datasources/local/local_document_loader.dart';
import 'datasources/local/local_comic_inspector.dart';
import 'datasources/local/local_file_system.dart';
import 'repositories/drift_misc_repositories.dart';
import 'repositories/drift_organization_repositories.dart';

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

final seriesRepositoryProvider = Provider<SeriesRepository>(
  (ref) => DriftSeriesRepository(ref.watch(appDatabaseProvider)),
);

final scanHistoryRepositoryProvider = Provider<ScanHistoryRepository>(
  (ref) => DriftScanHistoryRepository(ref.watch(appDatabaseProvider)),
);

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => DriftPreferencesRepository(ref.watch(appDatabaseProvider)),
);

// ---- Fontes locais ----

final storagePermissionProvider = Provider<StoragePermissionService>(
  (ref) => const StoragePermissionService(),
);

final coverStoreProvider = Provider<CoverStore>(
  (ref) => CoverStore(
    getApplicationSupportDirectory().then(
      (d) => Directory(p.join(d.path, 'covers')).create(recursive: true),
    ),
  ),
);

final fileSystemGatewayProvider = Provider<FileSystemGateway>(
  (ref) => const LocalFileSystemGateway(),
);

final comicInspectorProvider = Provider<ComicInspector>(
  (ref) => LocalComicInspector(covers: ref.watch(coverStoreProvider)),
);

// ---- Casos de uso ----

final scanLibraryProvider = Provider<ScanLibrary>(
  (ref) => ScanLibrary(
    comics: ref.watch(comicRepositoryProvider),
    folders: ref.watch(libraryFolderRepositoryProvider),
    series: ref.watch(seriesRepositoryProvider),
    history: ref.watch(scanHistoryRepositoryProvider),
    fileSystem: ref.watch(fileSystemGatewayProvider),
    inspector: ref.watch(comicInspectorProvider),
  ),
);

final relinkComicProvider = Provider<RelinkComic>(
  (ref) => RelinkComic(
    comics: ref.watch(comicRepositoryProvider),
    fileSystem: ref.watch(fileSystemGatewayProvider),
    inspector: ref.watch(comicInspectorProvider),
  ),
);

// ---- Leitor ----

final extractionCacheProvider = Provider<ExtractionCache>(
  (ref) => ExtractionCache(
    getTemporaryDirectory().then(
      (d) => Directory(p.join(d.path, 'reader')).create(recursive: true),
    ),
  ),
);

final documentLoaderProvider = Provider<ComicDocumentLoader>(
  (ref) => LocalDocumentLoader(ref.watch(extractionCacheProvider)),
);

final volumeKeyServiceProvider = Provider<VolumeKeyService>(
  (ref) => VolumeKeyService(),
);

// ---- Organização (Fase 4) ----

final collectionRepositoryProvider = Provider<CollectionRepository>(
  (ref) => DriftCollectionRepository(ref.watch(appDatabaseProvider)),
);

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => DriftBookmarkRepository(ref.watch(appDatabaseProvider)),
);

final cropRepositoryProvider = Provider<CropRepository>(
  (ref) => DriftCropRepository(ref.watch(appDatabaseProvider)),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => DriftHistoryRepository(ref.watch(appDatabaseProvider)),
);

final systemServiceProvider = Provider<SystemService>(
  (ref) => const SystemService(),
);

final cropServiceProvider = Provider<CropService>(
  (ref) => CropService(
    getApplicationSupportDirectory().then(
      (d) => Directory(p.join(d.path, 'crops')),
    ),
  ),
);

final comicImporterProvider = Provider<ComicImporter>(
  (ref) => ComicImporter(
    comics: ref.watch(comicRepositoryProvider),
    series: ref.watch(seriesRepositoryProvider),
    inspector: ref.watch(comicInspectorProvider),
  ),
);

final googleAuthProvider = Provider<GoogleAuth>((ref) => GoogleAuth());

final accountRepositoryProvider = Provider<DriftAccountRepository>(
  (ref) => DriftAccountRepository(ref.watch(appDatabaseProvider)),
);

final accountProvider = StreamProvider<AccountRow?>(
  (ref) => ref.watch(accountRepositoryProvider).watch(),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(appDatabaseProvider),
    DriveAppData(http.Client(), ref.watch(googleAuthProvider).driveToken),
    ref.watch(preferencesRepositoryProvider),
  ),
);

final removeComicProvider = Provider<RemoveComic>(
  (ref) => RemoveComic(
    comics: ref.watch(comicRepositoryProvider),
    crops: ref.watch(cropRepositoryProvider),
    series: ref.watch(seriesRepositoryProvider),
    deleteFile: (path) async {
      final f = File(path);
      if (await f.exists()) await f.delete();
    },
  ),
);

final organizeLibraryProvider = Provider<OrganizeLibrary>(
  (ref) => OrganizeLibrary(
    ref.watch(comicRepositoryProvider),
    const LocalOrganizeFiles(),
  ),
);

final mangaDexClientProvider = Provider<MangaDexClient>(
  (ref) => MangaDexClient(http.Client()),
);

/// Vitrine "Em cartaz". Para plugar outra fonte de metadados (ex.: Comic Vine
/// para HQs), troque ou combine o provedor aqui.
final showcaseProvider = Provider<ShowcaseProvider>(
  (ref) => AniListShowcase(http.Client()),
);

final webRepositoryProvider = Provider<WebRepository>(
  (ref) => WebRepository(ref.watch(preferencesRepositoryProvider)),
);

final searchDiscoveryProvider = Provider<SearchDiscovery>(
  (ref) => SearchDiscovery(http.Client()),
);

/// Cliente HTTP simples para checar se um site responde.
final plainHttpProvider = Provider<http.Client>((ref) => http.Client());

final safServiceProvider = Provider<SafService>(
  (ref) => const PlatformSafService(),
);

final linkPreviewProvider = Provider<LinkPreviewService>(
  (ref) => LinkPreviewService(http.Client()),
);

final webShortcutsProvider = Provider<WebShortcuts>(
  (ref) => WebShortcuts(
    ref.watch(comicRepositoryProvider),
    ref.watch(preferencesRepositoryProvider),
  ),
);
