import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/bubble_detector.dart';
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/features/reader/application/balloon_service.dart';

class _Detector extends BubbleDetector {
  _Detector(this.caixas) : super(caminhoModelo: 'x');
  final List<BubbleBox> caixas;
  int chamadas = 0;
  bool falhar = false;
  @override
  Future<List<BubbleBox>> detectarPreparado(Float32List p, int w, int h) async {
    chamadas++;
    if (falhar) throw StateError('falha');
    return caixas;
  }
}

void main() {
  late String pagina;
  late File correcoes;
  setUp(() {
    final dir = Directory.systemTemp.createTempSync();
    pagina = '${dir.path}/p.png';
    File(pagina)
        .writeAsBytesSync(img.encodePng(img.Image(width: 64, height: 64)));
    correcoes = File('${dir.path}/c.json');
  });

  const a = BubbleBox(1, 2, 30, 40);
  const b = BubbleBox(10, 20, 50, 60);

  BalloonService servico(_Detector d, {String? Function()? modelo}) =>
      BalloonService(
        obterModelo: () async => modelo == null ? 'm' : modelo(),
        criarDetector: (_) => d,
        arquivoCorrecoes: () async => correcoes,
      );

  test('detecta uma vez por página (cache)', () async {
    final d = _Detector([a, b]);
    final s = servico(d);
    expect(await s.balloonsOf(pagina), [a, b]);
    expect(await s.balloonsOf(pagina), [a, b]);
    expect(d.chamadas, 1);
  });

  test('sem modelo devolve null e tenta de novo quando ele aparece', () async {
    final d = _Detector([a]);
    String? modelo;
    final s = servico(d, modelo: () => modelo);
    expect(await s.balloonsOf(pagina), isNull);
    modelo = 'm';
    expect(await s.balloonsOf(pagina), [a]);
  });

  test('falha do detector vira null e não fica memorizada', () async {
    final d = _Detector([a])..falhar = true;
    final s = servico(d);
    expect(await s.balloonsOf(pagina), isNull);
    d.falhar = false;
    expect(await s.balloonsOf(pagina), [a]);
  });

  test('imagem ilegível vira null', () async {
    File(pagina).writeAsBytesSync([1, 2, 3]);
    expect(await servico(_Detector([a])).balloonsOf(pagina), isNull);
  });

  test(
    'remover e adicionar aplicam na hora, sem nova detecção, e persistem',
    () async {
      final d = _Detector([a, b]);
      final s = servico(d);
      await s.balloonsOf(pagina);
      await s.removerBalao(pagina, a);
      const novo = BubbleBox(5, 5, 20, 20);
      await s.adicionarBalao(pagina, novo);
      expect(await s.balloonsOf(pagina), [b, novo]);
      expect(d.chamadas, 1);

      // Outra instância (app reaberto) relê o arquivo.
      final s2 = servico(_Detector([a, b]));
      expect(await s2.balloonsOf(pagina), [b, novo]);

      // Remover um balão adicionado à mão o apaga de vez.
      await s2.removerBalao(pagina, novo);
      expect(await s2.balloonsOf(pagina), [b]);
    },
  );

  test('arquivo de correções corrompido é ignorado', () async {
    correcoes.writeAsStringSync('{lixo');
    expect(await servico(_Detector([a])).balloonsOf(pagina), [a]);
  });

  test('tons de cinza chegam com os 3 canais iguais', () {
    final cinza = img.Image(width: 8, height: 8, numChannels: 1)
      ..clear(img.ColorUint8(1)..[0] = 200);
    final t = prepararEntrada(cinza);
    const n = detectorTamanho * detectorTamanho;
    expect(t[0], closeTo(200 / 255, 1e-3));
    expect(t[n], closeTo(200 / 255, 1e-3));
    expect(t[2 * n], closeTo(200 / 255, 1e-3));
  });
}
