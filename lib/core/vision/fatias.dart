import 'dart:math' as math;
import 'dart:ui';

/// Plano de fatias quadradas sobrepostas para rodar o detector em resolução
/// maior (o modelo só vê 640×640 por vez, e uma página inteira reduzida a isso
/// perde o texto dos balões pequenos).
///
/// Cada fatia tem [lado] × o menor lado da página e avança com [sobreposicao]
/// de folga, de modo que um balão menor que a sobreposição aparece inteiro em
/// alguma fatia. Páginas com menor lado abaixo de [minimo] pixels não ganham
/// nada com fatias e devolvem lista vazia.
List<Rect> planoDeFatias(
  int largura,
  int altura, {
  double lado = 0.6,
  double sobreposicao = 0.25,
  int minimo = 900,
}) {
  final menor = math.min(largura, altura);
  if (menor < minimo) return const [];
  final tam = (menor * lado).round();
  final passo = math.max(1, (tam * (1 - sobreposicao)).round());

  List<int> posicoes(int total) {
    if (tam >= total) return [0];
    final ps = <int>[];
    for (var p = 0; p + tam < total; p += passo) {
      ps.add(p);
    }
    ps.add(total - tam); // última fatia encostada na borda
    return ps;
  }

  return [
    for (final y in posicoes(altura))
      for (final x in posicoes(largura))
        Rect.fromLTWH(
          x.toDouble(),
          y.toDouble(),
          math.min(tam, largura).toDouble(),
          math.min(tam, altura).toDouble(),
        ),
  ];
}
