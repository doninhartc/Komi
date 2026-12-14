import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/fatias.dart';

void main() {
  test('página pequena não ganha fatias', () {
    expect(planoDeFatias(800, 1200), isEmpty);
  });

  test(
    'página grande: fatias cobrem tudo, com sobreposição e dentro da página',
    () {
      const w = 1988, h = 3056;
      final fs = planoDeFatias(w, h);
      expect(fs.length, greaterThan(1));
      for (final f in fs) {
        expect(
          f.left >= 0 && f.top >= 0 && f.right <= w && f.bottom <= h,
          isTrue,
        );
      }
      // Todo pixel da página cai em alguma fatia.
      for (final (x, y) in [
        (0, 0),
        (w - 1, 0),
        (0, h - 1),
        (w - 1, h - 1),
        (w ~/ 2, h ~/ 2),
        (900, 1500),
      ]) {
        expect(
          fs.any((f) => f.contains(Offset(x.toDouble(), y.toDouble()))),
          isTrue,
          reason: '($x,$y)',
        );
      }
      // Fatias vizinhas se sobrepõem.
      expect(fs.first.overlaps(fs[1]) || fs.first.overlaps(fs.last), isTrue);
    },
  );
}
