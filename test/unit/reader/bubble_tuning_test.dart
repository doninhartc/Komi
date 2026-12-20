import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:komi/features/reader/application/balloon_navigation.dart';
import 'package:komi/features/reader/application/bubble_tuning.dart';

void main() {
  test('aumento do balão aceita até 400% e não passa disso', () {
    const t = BubbleTuning(fatorSalto: 4.0);
    expect(BubbleTuning.decode(t.encode()).fatorSalto, 4.0);
    expect(
      BubbleTuning.decode(const BubbleTuning(fatorSalto: 9).encode())
          .fatorSalto,
      maxFatorSalto,
    );
  });

  test('a 400% o balão cresce mas continua dentro da página', () {
    const pagina = Rect.fromLTWH(0, 0, 1000, 1500);
    const balao = Rect.fromLTWH(100, 100, 200, 120); // perto da borda
    final g = balaoSaltando(balao, const [], 4.0, pagina);
    expect(g.width, greaterThan(balao.width * 3)); // cresceu bastante
    expect(
      pagina.contains(g.topLeft) && pagina.contains(g.bottomRight),
      isTrue,
    );
    // Balão enorme: não estoura, cresce só até caber.
    const grande = Rect.fromLTWH(100, 100, 700, 600);
    final g2 = balaoSaltando(grande, const [], 4.0, pagina);
    expect(g2.right <= 1000.01 && g2.bottom <= 1500.01, isTrue);
  });
}
