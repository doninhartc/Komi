import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/services/saf_service.dart';
import 'package:komi/domain/usecases/comic_importer.dart';
import 'package:komi/features/scanner/application/drive_folder_import.dart';

class _FakeSaf implements SafService {
  @override
  Future<List<SafFile>> list(String treeUri) async => const [];
  @override
  Future<int> copy(String uri, String dest) async {
    if (uri.contains('quebrado')) throw Exception('sem rede');
    File(dest).writeAsBytesSync([1, 2, 3]);
    return 3;
  }
}

void main() {
  test('importa da pasta do Drive: novas entram, repetidas são descartadas, falha não derruba', () async {
    final dir = await Directory.systemTemp.createTemp('komi_drive');
    addTearDown(() => dir.delete(recursive: true));
    final vistos = <String>[];
    final imp = DriveFolderImport(
      saf: _FakeSaf(),
      destDir: Directory('${dir.path}/imported'),
      importFile: (path) async {
        vistos.add(path);
        return path.contains('Repetida')
            ? ImportOutcome.existing
            : ImportOutcome.added;
      },
    );
    final progresso = <int>[];
    final s = await imp.run(const [
      SafFile('Flash 01.cbz', 'content://x/1', 3),
      SafFile('Repetida.cbz', 'content://x/2', 3),
      SafFile('Quebrada.cbz', 'content://x/quebrado', 3),
      SafFile(
        'Flash 01.cbz',
        'content://x/4',
        3,
      ), // mesmo nome: não sobrescreve
    ], onProgress: (d, t, n) => progresso.add(d));
    expect((s.added, s.existing), (2, 1));
    expect(s.problems, ['Quebrada.cbz']);
    expect(File('${dir.path}/imported/Flash 01.cbz').existsSync(), isTrue);
    expect(File('${dir.path}/imported/Flash 01 (1).cbz').existsSync(), isTrue);
    expect(
      File('${dir.path}/imported/Repetida.cbz').existsSync(),
      isFalse,
    ); // cópia apagada
    expect(progresso.last, 4);
  });

  test('cancelar para no meio e mantém o que já entrou', () async {
    final dir = await Directory.systemTemp.createTemp('komi_drive');
    addTearDown(() => dir.delete(recursive: true));
    var feitos = 0;
    final imp = DriveFolderImport(
      saf: _FakeSaf(),
      destDir: dir,
      importFile: (p) async {
        feitos++;
        return ImportOutcome.added;
      },
    );
    final s = await imp.run(const [
      SafFile('a.cbz', 'content://a', 1),
      SafFile('b.cbz', 'content://b', 1),
    ], isCancelled: () => feitos >= 1);
    expect((s.added, s.cancelled), (1, true));
  });
}
