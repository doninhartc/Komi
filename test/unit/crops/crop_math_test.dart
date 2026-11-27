import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/features/crops/application/crop_math.dart';

void main() {
  const image = Rect.fromLTWH(0, 100, 400, 600);
  const crop = CropRect(0.25, 0.25, 0.75, 0.75);

  test('hitTest: cantos, interior e fora', () {
    expect(
      hitTestCrop(crop, image, const Offset(100, 250)),
      CropHandle.topLeft,
    );
    expect(
      hitTestCrop(crop, image, const Offset(300, 550)),
      CropHandle.bottomRight,
    );
    expect(hitTestCrop(crop, image, const Offset(200, 400)), CropHandle.move);
    expect(hitTestCrop(crop, image, const Offset(10, 120)), isNull);
  });

  test('mover não sai da imagem', () {
    expect(
      dragCrop(crop, CropHandle.move, 0.5, -0.9),
      const CropRect(0.5, 0, 1, 0.5),
    );
  });

  test('redimensionar respeita o tamanho mínimo e os limites', () {
    expect(
      dragCrop(crop, CropHandle.topLeft, 0.9, 0.9, minSize: 0.1),
      const CropRect(0.65, 0.65, 0.75, 0.75),
    );
    expect(
      dragCrop(crop, CropHandle.bottomRight, 2, 2),
      const CropRect(0.25, 0.25, 1, 1),
    );
    expect(
      dragCrop(crop, CropHandle.topRight, 0.1, -0.1),
      const CropRect(0.25, 0.15, 0.85, 0.75),
    );
  });

  test('conversão para pixels', () {
    final px = crop.toPixels(1000, 1500);
    expect((px.x, px.y, px.width, px.height), (250, 375, 500, 750));
    final edge = const CropRect(0.999, 0.999, 1, 1).toPixels(10, 10);
    expect(edge.width, greaterThanOrEqualTo(1));
  });

  test('containRect centraliza a imagem', () {
    expect(
      containRect(const Size(1000, 1500), const Size(400, 800)),
      const Rect.fromLTWH(0, 100, 400, 600),
    );
  });
}
