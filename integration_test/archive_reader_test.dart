// Validação do CBR no aparelho (seção 2.3): RAR4, RAR5, RAR5 sólido e ZIP
// com extensão .cbr, todos pelo mesmo caminho de código usado no app.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:komi/core/errors/failures.dart';
import 'package:komi/data/datasources/local/archive_reader.dart';
import 'package:komi/data/datasources/local/comicinfo_parser.dart';
import 'package:komi/domain/usecases/comic_file_rules.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'archive_fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  const resolver = ArchiveReaderResolver();

  setUpAll(() async {
    dir = await Directory(
      p.join((await getTemporaryDirectory()).path, 'fixtures'),
    ).create(recursive: true);
    for (final e in archiveFixtures.entries) {
      await File(p.join(dir.path, e.key)).writeAsBytes(base64Decode(e.value));
    }
  });
  tearDownAll(() => dir.delete(recursive: true));

  const expectedPages = [
    'Cap_01/pag1.png',
    'Cap_01/pag2.png',
    'Cap_01/pag3.jpg',
    'Cap_01/pag10.png',
  ];

  for (final name in [
    'rar4.cbr',
    'rar5.cbr',
    'rar5_solid.cbr',
    'zip_disfarcado.cbr',
    'normal.cbz',
  ]) {
    test('lê $name: páginas, ComicInfo e capa', () async {
      final path = p.join(dir.path, name);
      final reader = await resolver.forFile(path);
      final entries = await reader.list(path);
      final names = entries.map((e) => e.name).toList();

      expect(selectPageEntries(names), expectedPages);

      final infoEntry = findComicInfoEntry(names);
      expect(infoEntry, 'ComicInfo.xml');
      final meta = parseComicInfo(await reader.read(path, infoEntry!));
      expect(meta?.title, 'Teste RAR');
      expect(meta?.numericNumber, 2);

      final cover = await reader.read(path, expectedPages.first);
      expect(cover.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]); // PNG
    });
  }

  test('extractAll de RAR sólido grava todas as páginas', () async {
    final out = p.join(dir.path, 'extraido');
    final written = await const NativeArchiveReader().extractAll(
      p.join(dir.path, 'rar5_solid.cbr'),
      out,
    );
    expect(selectPageEntries(written), expectedPages);
    expect(await File(p.join(out, 'Cap_01/pag10.png')).exists(), isTrue);
  });

  test('arquivo corrompido gera falha tratável, sem travar', () async {
    final path = p.join(dir.path, 'corrompido.cbz');
    await expectLater(
      () async => (await resolver.forFile(path)).list(path),
      throwsA(isA<Failure>()),
    );
  });

  test('o arquivo original não é modificado', () async {
    final f = File(p.join(dir.path, 'rar5.cbr'));
    final before = await f.readAsBytes();
    final reader = await resolver.forFile(f.path);
    await reader.list(f.path);
    await reader.read(f.path, 'Cap_01/pag2.png');
    expect(await f.readAsBytes(), before);
  });
}
