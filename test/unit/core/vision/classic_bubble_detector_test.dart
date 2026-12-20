import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/classic_bubble_detector.dart';

void main() {
  test('detects white compact regions on a grey page', () {
    final page = img.Image(width: 600, height: 800);
    img.fill(page, color: img.ColorRgb8(90, 110, 130));
    img.fillRect(
      page,
      x1: 100,
      y1: 100,
      x2: 300,
      y2: 200,
      color: img.ColorRgb8(255, 255, 255),
    );
    img.fillRect(
      page,
      x1: 350,
      y1: 500,
      x2: 520,
      y2: 620,
      color: img.ColorRgb8(255, 255, 255),
    );

    final boxes = ClassicBubbleDetector().detect(page);

    expect(boxes, hasLength(2));
    final near = boxes.where(
      (b) => (b.x0 - 100).abs() <= 3 && (b.y0 - 100).abs() <= 3,
    );
    expect(near, hasLength(1));
    expect(
      boxes.where((b) => (b.x0 - 350).abs() <= 3 && (b.y0 - 500).abs() <= 3),
      hasLength(1),
    );
  });

  test(
    'ignores a fully white page (background is too large to be a bubble)',
    () {
      final page = img.Image(width: 400, height: 600);
      img.fill(page, color: img.ColorRgb8(255, 255, 255));

      expect(ClassicBubbleDetector().detect(page), isEmpty);
    },
  );
}
