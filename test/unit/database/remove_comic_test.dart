import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/repositories/drift_organization_repositories.dart';
import 'package:komi/domain/usecases/remove_comic.dart';

import 'test_database.dart';

void main() {
  test('remove a obra do banco e depois os arquivos internos', () async {
    final db = createTestDatabase();
    final comics = DriftComicRepository(db);
    final crops = DriftCropRepository(db);
    final dir = await Directory.systemTemp.createTemp('komi_rm');
    addTearDown(() => dir.delete(recursive: true));
    final img = File('${dir.path}/crop.png')..writeAsBytesSync([1]);
    final id = await comics.insert(sampleDraft('Akira'));
    await crops.add(id, 0, img.path);

    final apagados = <String>[];
    final remove = RemoveComic(
      comics: comics,
      crops: crops,
      series: DriftSeriesRepository(db),
      deleteFile: (p) async {
        apagados.add(p);
        await File(p).delete();
      },
    );
    await remove(id);

    expect(await comics.getById(id), isNull);
    expect(await db.select(db.crops).get(), isEmpty); // cascata
    expect(apagados, [img.path]);
    expect(img.existsSync(), isFalse);
    await remove(id); // repetir é inofensivo
    await db.close();
  });
}
