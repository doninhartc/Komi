import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/domain/entities/comic.dart';
import 'package:komi/domain/enums/enums.dart';
import 'package:komi/domain/usecases/organize_library.dart';
import 'package:path/path.dart' as p;

import '../database/test_database.dart';

class _Arquivos implements OrganizeFiles {
  @override
  Future<bool> exists(String path) async => File(path).existsSync();
  @override
  Future<void> createDir(String path) async =>
      Directory(path).createSync(recursive: true);
  @override
  Future<void> move(String from, String to) async => File(from).renameSync(to);
}

void main() {
  test('nome da série a partir do título', () {
    expect(seriesNameFromTitle('Flash Absoluto 07'), 'Flash Absoluto');
    expect(
      seriesNameFromTitle('Superior Homem-Aranha #01 (1)'),
      'Superior Homem-Aranha',
    );
    expect(seriesNameFromTitle('Berserk Vol. 12'), 'Berserk');
    expect(seriesNameFromTitle('Akira - Capítulo 3'), 'Akira');
    expect(seriesNameFromTitle('Watchmen'), 'Watchmen');
    expect(seriesNameFromTitle('2001'), '2001'); // só número: mantém
    expect(folderSafeName('A/B:C'), 'A B C');
  });

  test('propõe só séries com 2+ obras e pula as já organizadas', () {
    Comic c(int id, String t, String path) => Comic(
      id: id,
      title: t,
      sourceType: SourceType.localCbz,
      sourcePath: path,
      sourceIdentifier: 'local:$path',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final grupos = planOrganization([
      c(1, 'Flash Absoluto 01', '/HQs/Flash Absoluto 01.cbz'),
      c(2, 'Flash Absoluto 07', '/HQs/Flash Absoluto 07.cbz'),
      c(3, 'Watchmen', '/HQs/Watchmen.cbz'),
      c(4, 'Berserk 1', '/HQs/Berserk/Berserk 1.cbz'),
      c(5, 'Berserk 2', '/HQs/Berserk/Berserk 2.cbz'),
    ]);
    expect(grupos.map((g) => g.nome), ['Flash Absoluto']);
    expect(grupos.single.destino, '/HQs/Flash Absoluto');
  });

  test(
    'organização automática: só dentro da pasta do app, até série única',
    () {
      Comic c(int id, String t, String path) => Comic(
        id: id,
        title: t,
        sourceType: SourceType.localCbz,
        sourcePath: path,
        sourceIdentifier: 'local:$path',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      final plano = planImportedOrganization([
        c(1, 'Akira 01', '/app/imported/Akira 01.cbz'),
        c(2, 'Akira 02', '/app/imported/Akira/Akira 02.cbz'),
        c(3, 'Watchmen', '/app/imported/Watchmen.cbz'),
        c(4, 'Berserk 3', '/HQs/Berserk 3.cbz'),
      ], '/app/imported');
      expect(plano.map((m) => m.to), [
        '/app/imported/Akira/Akira 01.cbz',
        '/app/imported/Watchmen/Watchmen.cbz',
      ]);
    },
  );

  test('move, atualiza o caminho, mantém o id e desfaz', () async {
    final db = createTestDatabase();
    final repo = DriftComicRepository(db);
    final dir = await Directory.systemTemp.createTemp('komi_org');
    addTearDown(() => dir.delete(recursive: true));
    final ids = <int>[];
    for (final n in ['Flash Absoluto 01', 'Flash Absoluto 07']) {
      final f = File(p.join(dir.path, '$n.cbz'))..writeAsBytesSync([1, 2, 3]);
      ids.add(
        await repo.insert(
          ComicDraft(
            title: n,
            sourceType: SourceType.localCbz,
            sourcePath: f.path,
            sourceIdentifier: 'local:${f.path}',
            pageCount: 3,
          ),
        ),
      );
    }
    // Um terceiro cujo destino já existe: deve ser pulado, sem sobrescrever.
    final conflito = File(p.join(dir.path, 'Flash Absoluto 09.cbz'))
      ..writeAsBytesSync([9]);
    final idC = await repo.insert(
      ComicDraft(
        title: 'Flash Absoluto 09',
        sourceType: SourceType.localCbz,
        sourcePath: conflito.path,
        sourceIdentifier: 'local:${conflito.path}',
        pageCount: 1,
      ),
    );
    Directory(p.join(dir.path, 'Flash Absoluto')).createSync();
    File(p.join(dir.path, 'Flash Absoluto', 'Flash Absoluto 09.cbz'))
        .writeAsBytesSync([7]);

    final todos = [for (final c in await repo.watchAll().first) c];
    final grupo = planOrganization(todos).single..nome = 'Flash Absoluto';
    final uc = OrganizeLibrary(repo, _Arquivos());
    final r = await uc.run(grupo.movimentos);

    expect(r.moved, hasLength(2));
    expect(r.skipped.keys, ['Flash Absoluto 09']);
    expect(
      File(p.join(dir.path, 'Flash Absoluto', 'Flash Absoluto 01.cbz'))
          .existsSync(),
      isTrue,
    );
    expect(
      File(p.join(dir.path, 'Flash Absoluto 01.cbz')).existsSync(),
      isFalse,
    );
    expect(
      (await repo.getById(ids.first))!.sourcePath,
      p.join(dir.path, 'Flash Absoluto', 'Flash Absoluto 01.cbz'),
    );
    expect(conflito.readAsBytesSync(), [9]); // intacto
    expect(await repo.getById(idC), isNotNull);

    final n = await uc.undo(r.moved);
    expect(n, 2);
    expect(
      File(p.join(dir.path, 'Flash Absoluto 01.cbz')).existsSync(),
      isTrue,
    );
    expect(
      (await repo.getById(ids.first))!.sourcePath,
      p.join(dir.path, 'Flash Absoluto 01.cbz'),
    );
    await db.close();
  });
}
