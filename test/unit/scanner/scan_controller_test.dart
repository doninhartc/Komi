import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/providers.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_library_folder_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/domain/entities/library_folder.dart';
import 'package:komi/domain/repositories/scan_ports.dart';
import 'package:komi/domain/usecases/scan_library.dart';
import 'package:komi/features/scanner/application/scan_controller.dart';

import '../database/test_database.dart';
import '../domain/scan_library_test.dart' show FakeFs, FakeInspector;

/// Escaneamento que emite andamento e depois falha de forma inesperada
/// (ex.: banco indisponível), simulando um erro fora do tratamento por arquivo.
class _FailingScan extends ScanLibrary {
  _FailingScan(AppDatabase db, FileSystemGateway fs, ComicInspector inspector)
    : super(
        comics: DriftComicRepository(db),
        folders: DriftLibraryFolderRepository(db),
        series: DriftSeriesRepository(db),
        history: DriftScanHistoryRepository(db),
        fileSystem: fs,
        inspector: inspector,
      );

  @override
  Stream<ScanEvent> call(
    List<LibraryFolder> targets, {
    ScanCancellation? cancellation,
  }) async* {
    yield const ScanProgress(stage: ScanStage.checking, folderPath: '');
    throw StateError('banco indisponível');
  }
}

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test(
    'erro inesperado vira ScanFailed com a mensagem, não "cancelado"',
    () async {
      final fs = FakeFs();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          scanLibraryProvider.overrideWithValue(
            _FailingScan(db, fs, FakeInspector(fs)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final folders = DriftLibraryFolderRepository(db);
      await folders.add('/c');
      final targets = await folders.getAll();

      final states = <ScanState>[];
      container.listen(
        scanControllerProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      await container
          .read(scanControllerProvider.notifier)
          .start(only: targets);
      await pumpEventQueue();

      final last = states.last;
      expect(last, isA<ScanFailed>());
      expect((last as ScanFailed).message, contains('banco indisponível'));
      expect(states.whereType<ScanFinished>(), isEmpty);

      // Pode ser fechado e um novo escaneamento pode começar.
      container.read(scanControllerProvider.notifier).dismiss();
      expect(container.read(scanControllerProvider), isA<ScanIdle>());
    },
  );

  test('sucesso continua terminando em ScanFinished', () async {
    final fs = FakeFs()..files['/c/a.cbz'] = 'A';
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        scanLibraryProvider.overrideWithValue(
          ScanLibrary(
            comics: DriftComicRepository(db),
            folders: DriftLibraryFolderRepository(db),
            series: DriftSeriesRepository(db),
            history: DriftScanHistoryRepository(db),
            fileSystem: fs,
            inspector: FakeInspector(fs),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final folders = DriftLibraryFolderRepository(db);
    await folders.add('/c');
    final sub = container.listen(scanControllerProvider, (_, _) {});

    await container
        .read(scanControllerProvider.notifier)
        .start(only: await folders.getAll());
    for (
      var i = 0;
      i < 50 && container.read(scanControllerProvider) is ScanRunning;
      i++
    ) {
      await pumpEventQueue();
    }

    final state = sub.read();
    expect(state, isA<ScanFinished>());
    expect((state as ScanFinished).summary.added, 1);
  });
}
