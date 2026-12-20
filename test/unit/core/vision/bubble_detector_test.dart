import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/bubble_detector.dart';

void main() {
  test(
    'prepararEntrada gera NCHW 3x640x640 em 0-1 com canais na ordem R, G, B',
    () {
      final pagina = img.Image(width: 100, height: 50);
      img.fill(pagina, color: img.ColorRgb8(255, 0, 128));

      final dados = prepararEntrada(pagina);
      const n = detectorTamanho * detectorTamanho;

      expect(dados.length, 3 * n);
      expect(dados[0], closeTo(1.0, 1e-6)); // R
      expect(dados[n], closeTo(0.0, 1e-6)); // G
      expect(dados[2 * n], closeTo(128 / 255, 1e-3)); // B
      expect(dados[n - 1], closeTo(1.0, 1e-6)); // último pixel do canal R
    },
  );

  test('decodificarSaida mapeia labels, scores e caixas de forma achatada', () {
    final dets = decodificarSaida(
      [0, 2],
      [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
      [0.9, 0.4],
    );

    expect(dets, hasLength(2));
    expect(dets[0].label, 0);
    expect(dets[0].score, closeTo(0.9, 1e-6));
    expect(dets[0].x0, 10);
    expect(dets[0].y1, 40);
    expect(dets[1].label, 2);
    expect(dets[1].x1, 70);
    expect(dets[1].y1, 80);
  });
}
