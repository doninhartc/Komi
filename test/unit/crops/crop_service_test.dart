import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/data/datasources/local/crop_service.dart';

void main() {
  test('recorta em resolução original e grava PNG à parte', () async {
    final dir = await Directory.systemTemp.createTemp('komi_crop_svc');
    final src = File('${dir.path}/page.jpg')
      ..writeAsBytesSync(img.encodeJpg(img.Image(width: 600, height: 900)));
    final before = await src.readAsBytes();

    final service = CropService(Future.value(Directory('${dir.path}/crops')));
    final out = await service
        .create(
          sourcePath: src.path,
          comicId: 1,
          page: 0,
          left: 0.15,
          top: 0.15,
          right: 0.85,
          bottom: 0.85,
        )
        .timeout(const Duration(seconds: 20));

    final png = img.decodePng(await File(out).readAsBytes())!;
    expect((png.width, png.height), (420, 630));
    expect(await src.readAsBytes(), before, reason: 'página original intacta');
    await dir.delete(recursive: true);
  });
}
