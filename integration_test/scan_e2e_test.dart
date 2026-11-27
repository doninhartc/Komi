// Escaneamento de ponta a ponta no aparelho (RF-003, RF-004, RF-005) com
// sistema de arquivos, leitores ZIP/RAR nativos e geração de capas reais.
// Tudo acontece no diretório temporário do app — nada fora dele é tocado.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:komi/data/database/app_database.dart';
import 'package:komi/data/datasources/local/cover_store.dart';
import 'package:komi/data/datasources/local/local_comic_inspector.dart';
import 'package:komi/data/datasources/local/local_file_system.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_library_folder_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/domain/enums/source_type.dart';
import 'package:komi/domain/usecases/scan_library.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'archive_fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late Directory library;
  late AppDatabase db;
  late DriftComicRepository comics;
  late DriftLibraryFolderRepository folders;
  late ScanLibrary scan;

  Future<void> page(String path, int n, {int w = 1200, int h = 1800}) async {
    final image = img.Image(width: w, height: h)
      ..clear(img.ColorRgb8((n * 37) % 255, 90, 160));
    await File(path).parent.create(recursive: true);
    await File(path).writeAsBytes(img.encodeJpg(image, quality: 70));
  }

  setUpAll(() async {
    root = await Directory(
      p.join((await getTemporaryDirectory()).path, 'scan_e2e'),
    ).create(recursive: true);
    library = await Directory(p.join(root.path, 'Quadrinhos')).create();

    // Arquivos compactados (RAR4, RAR5, sólido, ZIP disfarçado, CBZ, corrompido).
    for (final e in archiveFixtures.entries) {
      final dir = e.key == 'corrompido.cbz' ? 'Ruins' : 'Arquivos';
      final f = File(p.join(library.path, dir, e.key));
      await f.parent.create(recursive: true);
      await f.writeAsBytes(base64Decode(e.value));
    }
    // Pasta de imagens com páginas grandes, subpasta e pasta de uma página.
    for (final n in [1, 2, 10]) {
      await page(p.join(library.path, 'Manga', 'Vol 01', '$n.jpg'), n);
    }
    await page(
      p.join(library.path, 'Manga', 'Vol 01', 'Extras', 'arte.jpg'),
      4,
    );
    await page(p.join(library.path, 'Avulsa', 'capa.jpg'), 5, w: 600, h: 900);
    // Lixo que deve ser ignorado.
    await File(p.join(library.path, 'Manga', '.nomedia')).writeAsString('');
    await File(p.join(library.path, 'leia-me.txt')).writeAsString('x');
    await Directory(p.join(library.path, 'Vazia')).create();

    db = AppDatabase(NativeDatabase.memory());
    comics = DriftComicRepository(db);
    folders = DriftLibraryFolderRepository(db);
    scan = ScanLibrary(
      comics: comics,
      folders: folders,
      series: DriftSeriesRepository(db),
      history: DriftScanHistoryRepository(db),
      fileSystem: const LocalFileSystemGateway(),
      inspector: LocalComicInspector(
        covers: CoverStore(Directory(p.join(root.path, 'covers')).create()),
      ),
    );
  });

  tearDownAll(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<ScanSummary> run() async {
    final events = await scan(await folders.getAll()).toList();
    return (events.last as ScanCompleted).summary;
  }

  testWidgets('escaneia a biblioteca de exemplo', (tester) async {
    await folders.add(library.path);
    final s = await tester.runAsync(run);

    // 5 arquivos válidos + 1 corrompido + 3 pastas de imagens.
    expect(s!.found, 9);
    expect(s.added, 8);
    expect(s.issues.single.path, endsWith('corrompido.cbz'));

    final all = await comics.watchAll().first;
    final byType = <SourceType, int>{};
    for (final c in all) {
      byType[c.sourceType] = (byType[c.sourceType] ?? 0) + 1;
    }
    expect(byType[SourceType.localCbr], 4);
    expect(byType[SourceType.localCbz], 1);
    expect(byType[SourceType.localFolder], 3);

    // ComicInfo.xml: título; sem ComicInfo: nome da pasta.
    expect(all.where((c) => c.title == 'Teste RAR'), hasLength(5));
    final vol = all.firstWhere((c) => c.title == 'Vol 01');
    expect(vol.pageCount, 3);
    expect(all.firstWhere((c) => c.title == 'Avulsa').pageCount, 1);

    // Capas geradas e reduzidas.
    for (final c in all) {
      expect(c.coverPath, isNotNull, reason: c.title);
      expect(await File(c.coverPath!).exists(), isTrue);
    }
    final cover = img.decodeJpg(await File(vol.coverPath!).readAsBytes())!;
    expect(cover.width, CoverStore.maxWidth);
    expect(cover.height, 540);
  });

  testWidgets('reescaneamento não duplica e detecta arquivo movido', (
    tester,
  ) async {
    final before = await comics.count();
    final rar4 = File(p.join(library.path, 'Arquivos', 'rar4.cbr'));
    final original = (await comics.watchAll().first).firstWhere(
      (c) => c.sourcePath == rar4.path,
    );
    await comics.setFavorite(original.id, true);

    final moved = await rar4.rename(
      p.join(library.path, 'Manga', 'movido.cbr'),
    );
    final s = await tester.runAsync(run);

    expect(s!.added, 0);
    expect(s.relinked, 1);
    expect(s.becameUnavailable, 1);
    expect(await comics.count(), before);
    final c = (await comics.getById(original.id))!;
    expect(c.sourcePath, moved.path);
    expect(c.isAvailable, isTrue);
    expect(c.isFavorite, isTrue);
  });
}
