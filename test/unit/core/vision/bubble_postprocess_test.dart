import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/bubble_postprocess.dart';

RawDetection d(
  int label,
  double score,
  double x0,
  double y0,
  double x1,
  double y1,
) => RawDetection(label: label, score: score, x0: x0, y0: y0, x1: x1, y1: y1);

void main() {
  test('suprime duplicata sobre o mesmo balão e mantém o de maior score', () {
    final res = filtrarBaloes([
      d(0, 0.95, 100, 100, 300, 200),
      d(1, 0.80, 110, 105, 290, 195), // mesma região, IoU alto
    ]);
    expect(res, hasLength(1));
    expect(res.single.score, 0.95);
  });

  test('mantém balões distantes', () {
    final res = filtrarBaloes([
      d(0, 0.9, 0, 0, 100, 100),
      d(1, 0.9, 500, 500, 600, 600),
    ]);
    expect(res, hasLength(2));
  });

  test(
    'descarta score abaixo de 0,5, texto solto (classe 2) e caixa vazia',
    () {
      final res = filtrarBaloes([
        d(0, 0.49, 0, 0, 100, 100),
        d(2, 0.99, 200, 200, 300, 300),
        d(0, 0.9, 50, 50, 50, 80),
        d(0, 0.9, 400, 400, 500, 500),
      ]);
      expect(res, hasLength(1));
      expect(res.single.x0, 400);
    },
  );

  test('suprime com IoU alto e mantém com IoU baixo', () {
    final acima = filtrarBaloes([
      d(0, 0.9, 0, 0, 100, 100),
      d(0, 0.8, 0, 0, 100, 90),
    ]);
    expect(acima, hasLength(1)); // IoU = 0,9
    final abaixo = filtrarBaloes([
      d(0, 0.9, 0, 0, 100, 100),
      d(0, 0.8, 90, 90, 190, 190),
    ]);
    expect(abaixo, hasLength(2)); // IoU ≈ 0,0005
  });
}
