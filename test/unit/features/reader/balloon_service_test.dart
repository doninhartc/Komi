import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:komi/core/vision/bubble_detector.dart';
import 'package:komi/core/vision/bubble_postprocess.dart';
import 'package:komi/core/vision/classic_bubble_detector.dart';
import 'package:komi/features/reader/application/balloon_service.dart';

class _Detector extends BubbleDetector {
  _Detector(this.caixas, {List<double>? scores})
    : scores = scores ?? List.filled(caixas.length, 0.9),
      super(caminhoModelo: 'x');
  final List<BubbleBox> caixas;
  final List<double> scores;
  int chamadas = 0;
  bool falhar = false;
  @override
  Future<List<RawDetection>> detectarPreparado(
    Float32List p,
    int w,
    int h,
  ) async {
    chamadas++;
    if (falhar) throw StateError('falha');
    return [
      for (final (i, c) in caixas.indexed)
        RawDetection(
          label: 0,
          score: scores[i],
          x0: c.x0.toDouble(),
          y0: c.y0.toDouble(),
          x1: c.x1.toDouble(),
          y1: c.y1.toDouble(),
        ),
    ];
  }
}

void main() {
  late String pagina;
  late File correcoes;
  late File registro;
  setUp(() {
    final dir = Directory.systemTemp.createTempSync();
    pagina = '${dir.path}/p.png';
    File(pagina)
        .writeAsBytesSync(img.encodePng(img.Image(width: 64, height: 64)));
    correcoes = File('${dir.path}/c.json');
    registro = File('${dir.path}/log.jsonl');
  });

  const a = BubbleBox(1, 2, 30, 40);
  const b = BubbleBox(10, 20, 50, 60);

  BalloonService servico(_Detector d, {String? Function()? modelo}) =>
      BalloonService(
        obterModelo: () async => modelo == null ? 'm' : modelo(),
        criarDetector: (_) => d,
        arquivoCorrecoes: () async => correcoes,
        arquivoRegistro: () async => registro,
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

  test('sensibilidade muda o resultado sem rodar o modelo de novo', () async {
    final d = _Detector([a, b], scores: [0.9, 0.3]);
    final s = servico(d);
    expect(await s.balloonsOf(pagina), [a]); // limiar 0,5 corta o de 0,3
    s.limiarScore = () => 0.2;
    expect(await s.balloonsOf(pagina), [a, b]);
    expect(d.chamadas, 1);
  });

  test('cada correção entra no registro local', () async {
    final s = servico(_Detector([a, b]));
    await s.balloonsOf(pagina);
    await s.removerBalao(pagina, a);
    await s.adicionarBalao(pagina, const BubbleBox(5, 5, 20, 20));
    final linhas = registro
        .readAsLinesSync()
        .map((l) => jsonDecode(l) as Map<String, dynamic>)
        .toList();
    expect(linhas.map((l) => l['acao']), ['removeu', 'adicionou']);
    expect(linhas.first['caixa'], [1, 2, 30, 40]);
    expect(linhas.first['limiar'], 0.5);
  });
}
