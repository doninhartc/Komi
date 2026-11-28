import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/errors/failures.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_library_folder_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/domain/entities/comic_metadata.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:komi/domain/repositories/scan_ports.dart';
import 'package:komi/domain/usecases/relink_comic.dart';
import 'package:komi/domain/usecases/scan_library.dart';
import 'package:komi/domain/usecases/scan_planner.dart';

import '../database/test_database.dart';

/// Sistema de arquivos em memória: caminho → conteúdo (impressão digital).
class FakeFs implements FileSystemGateway {
  final files = <String, String>{};
  final unreadable = <String>{};

  /// Raízes cuja listagem falha por inteiro (pasta removida, permissão revogada).
  final failingRoots = <String>{};

  @override
  Future<FileListing> listFiles(String root, {required bool recursive}) async {
    if (failingRoots.contains(root)) {
      throw FileSystemException('Permissão negada', root);
    }
    final out = files.keys.where((f) {
      if (!f.startsWith('$root/')) return false;
      return recursive || !f.substring(root.length + 1).contains('/');
    }).toList();
    return FileListing(out, [
      for (final u in unreadable) ScanIssue(u, 'Sem permissão'),
    ]);
  }

  @override
  Future<bool> exists(String path, {required SourceType type}) async =>
      type == SourceType.localFolder
      ? files.keys.any((f) => f.startsWith('$path/'))
      : files.containsKey(path);
}

class FakeInspector implements ComicInspector {
  FakeInspector(this.fs);
  final FakeFs fs;
  final calls = <String>[];

  @override
  Future<String> fingerprint(ScanCandidate c) async => c.isFolder
      ? 'dir:${c.imagePaths.map((p) => fs.files[p]).join(',')}'
      : 'file:${fs.files[c.path]}';

  @override
  Future<ComicInspection> inspect(ScanCandidate c) async {
    calls.add(c.path);
    if (fs.files[c.path] == 'CORRUPT') {
      throw const CorruptedFileFailure('ZIP inválido');
    }
    final meta = fs.files[c.path] == 'WITH_INFO'
        ? const ComicMetadata(
            title: 'Do ComicInfo',
            series: 'Saga',
            number: '2',
          )
        : null;
    return ComicInspection(
      pageCount: c.isFolder ? c.imagePaths.length : 20,
      fingerprint: await fingerprint(c),
      metadata: meta,
    );
  }
}

void main() {
  late AppDatabase db;
  late FakeFs fs;
  late FakeInspector inspector;
  late DriftComicRepository comics;
  late DriftLibraryFolderRepository folders;
  late ScanLibrary scan;

  setUp(() {
    db = createTestDatabase();
    fs = FakeFs();
    inspector = FakeInspector(fs);
    comics = DriftComicRepository(db);
    folders = DriftLibraryFolderRepository(db);
    scan = ScanLibrary(
      comics: comics,
      folders: folders,
      series: DriftSeriesRepository(db),
      history: DriftScanHistoryRepository(db),
      fileSystem: fs,
      inspector: inspector,
    );
  });
  tearDown(() => db.close());

  Future<ScanSummary> runScan() async {
    final events = await scan(await folders.getAll()).toList();
    expect(events.whereType<ScanProgress>(), isNotEmpty);
    return (events.last as ScanCompleted).summary;
  }

  test('cadastra arquivos e pastas, com resumo', () async {
    await folders.add('/c');
    fs.files.addAll({
      '/c/a.cbz': 'A',
      '/c/Cap 1/01.jpg': 'i1',
      '/c/Cap 1/02.jpg': 'i2',
      '/c/b.cbr': 'WITH_INFO',
    });

    final s = await runScan();
    expect(s.found, 3);
    expect(s.added, 3);
    expect(s.issues, isEmpty);

    final all = await comics.watchAll().first;
    expect(
      all.map((c) => c.title),
      containsAll(['a', 'Cap 1', 'Do ComicInfo']),
    );
    final withInfo = all.firstWhere((c) => c.title == 'Do ComicInfo');
    expect(withInfo.seriesId, isNotNull);
    expect(withInfo.seriesNumber, 2);
    expect(all.firstWhere((c) => c.title == 'Cap 1').pageCount, 2);

    final history = await db.select(db.scanHistory).getSingle();
    expect(history.status, ProcessStatus.completed);
    expect(history.comicsAdded, 3);
    expect((await folders.getAll()).single.lastScannedAt, isNotNull);
  });

  test('reescanear não duplica nem reinspeciona (RN-008)', () async {
    await folders.add('/c');
    fs.files['/c/a.cbz'] = 'A';
    await runScan();
    inspector.calls.clear();

    final s = await runScan();
    expect(s.added, 0);
    expect(s.alreadyInLibrary, 1);
    expect(inspector.calls, isEmpty);
    expect(await comics.count(), 1);
  });

  test('arquivo corrompido não interrompe os demais (RF-003)', () async {
    await folders.add('/c');
    fs.files.addAll({'/c/ruim.cbz': 'CORRUPT', '/c/bom.cbz': 'B'});
    fs.unreadable.add('/c/Privada');
    final s = await runScan();
    expect(s.added, 1);
    expect(
      s.issues.map((i) => i.path),
      containsAll(['/c/ruim.cbz', '/c/Privada']),
    );
    expect(
      (await db.select(db.scanHistory).getSingle()).status,
      ProcessStatus.completedWithErrors,
    );
  });

  test('busca sem subpastas quando desativada (RN-003)', () async {
    final id = await folders.add('/c');
    await folders.setRecursive(id, false);
    fs.files.addAll({'/c/a.cbz': 'A', '/c/Sub/b.cbz': 'B'});
    expect((await runScan()).added, 1);
  });

  test('obra removida fica indisponível e mantém dados (RF-005)', () async {
    await folders.add('/c');
    fs.files['/c/a.cbz'] = 'A';
    await runScan();
    final id = (await comics.watchAll().first).single.id;
    await comics.setFavorite(id, true);

    fs.files.remove('/c/a.cbz');
    final s = await runScan();
    expect(s.becameUnavailable, 1);
    final c = (await comics.getById(id))!;
    expect(c.isAvailable, isFalse);
    expect(c.isFavorite, isTrue);

    fs.files['/c/a.cbz'] = 'A';
    expect((await runScan()).becameAvailable, 1);
    expect((await comics.getById(id))!.isAvailable, isTrue);
  });

  test(
    'obra movida é revinculada pela impressão digital, sem duplicar',
    () async {
      await folders.add('/c');
      fs.files['/c/velho/a.cbz'] = 'CONTEUDO';
      await runScan();
      final id = (await comics.watchAll().first).single.id;
      await comics.setCompleted(id, true);

      fs.files
        ..remove('/c/velho/a.cbz')
        ..['/c/novo/a_renomeado.cbz'] = 'CONTEUDO';
      final s = await runScan();

      expect(s.relinked, 1);
      expect(s.added, 0);
      final c = (await comics.getById(id))!;
      expect(c.sourcePath, '/c/novo/a_renomeado.cbz');
      expect(c.isAvailable, isTrue);
      expect(c.isCompleted, isTrue);
      expect(await comics.count(), 1);
    },
  );

  test(
    'pasta que não pode ser listada falha sozinha e fecha o histórico',
    () async {
      await folders.add('/sumiu');
      await folders.add('/c');
      fs.failingRoots.add('/sumiu');
      fs.files['/c/a.cbz'] = 'A';

      final s = await runScan();

      // As demais pastas continuam sendo escaneadas (RF-003).
      expect(s.added, 1);
      expect(s.foldersScanned, 1);
      expect(s.issues.map((i) => i.path), contains('/sumiu'));

      // Nenhum registro fica preso em "running".
      final history = await db.select(db.scanHistory).get();
      expect(history, hasLength(2));
      expect(
        history.map((h) => h.status),
        isNot(contains(ProcessStatus.running)),
      );
      final failed = history.firstWhere((h) => h.rootPath == '/sumiu');
      expect(failed.status, ProcessStatus.failed);
      expect(failed.errorsCount, 1);
      expect(failed.finishedAt, isNotNull);

      // A pasta que falhou não é marcada como escaneada.
      final all = await folders.getAll();
      expect(all.firstWhere((f) => f.path == '/sumiu').lastScannedAt, isNull);
      expect(all.firstWhere((f) => f.path == '/c').lastScannedAt, isNotNull);
    },
  );

  test('cancelamento interrompe e registra o estado', () async {
    await folders.add('/c');
    for (var i = 0; i < 5; i++) {
      fs.files['/c/$i.cbz'] = '$i';
    }
    final cancel = ScanCancellation();
    final events = <ScanEvent>[];
    await for (final e in scan(await folders.getAll(), cancellation: cancel)) {
      events.add(e);
      if (e is ScanProgress &&
          e.stage == ScanStage.processing &&
          e.processed == 2) {
        cancel.cancel();
      }
    }
    final s = (events.last as ScanCompleted).summary;
    expect(s.cancelled, isTrue);
    expect(s.added, lessThan(5));
    expect(
      (await db.select(db.scanHistory).getSingle()).status,
      ProcessStatus.cancelled,
    );
  });

  group('RelinkComic (RF-005, manual)', () {
    late RelinkComic relink;
    setUp(
      () => relink = RelinkComic(
        comics: comics,
        fileSystem: fs,
        inspector: inspector,
      ),
    );

    test('sugere primeiro a opção com o mesmo conteúdo e revincula', () async {
      await folders.add('/c');
      fs.files['/c/a.cbz'] = 'X';
      await runScan();
      final comic = (await comics.watchAll().first).single;
      fs.files
        ..remove('/c/a.cbz')
        ..['/outro/z.cbz'] = 'Y'
        ..['/outro/a.cbr'] = 'X';
      await comics.setAvailable(comic.id, false);

      final options = await relink.optionsIn(comic, '/outro');
      expect(options.first.name, 'a.cbr');
      expect(options.first.matches, isTrue);
      expect(options.last.matches, isFalse);

      await relink.apply(
        (await comics.getById(comic.id))!,
        options.first.candidate,
      );
      final c = (await comics.getById(comic.id))!;
      expect(c.sourcePath, '/outro/a.cbr');
      expect(c.sourceType, SourceType.localCbr);
      expect(c.isAvailable, isTrue);
    });

    test('recusa local que já pertence a outra obra', () async {
      await folders.add('/c');
      fs.files.addAll({'/c/a.cbz': 'A', '/c/b.cbz': 'B'});
      await runScan();
      final a = (await comics.watchAll().first).firstWhere(
        (c) => c.title == 'a',
      );
      final options = await relink.optionsIn(a, '/c');
      final b = options.firstWhere((o) => o.name == 'b.cbz');
      expect(
        () => relink.apply(a, b.candidate),
        throwsA(isA<ConflictFailure>()),
      );
    });
  });
}
