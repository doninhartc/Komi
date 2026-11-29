import 'dart:ui';

import '../../../core/vision/classic_bubble_detector.dart';
import '../../../domain/reader/reader_models.dart';
import 'view_math.dart';

/// Ordem de leitura dos balões de uma página (RF-015).
///
/// Agrupa por linha (centro vertical dentro de metade da altura média) e
/// ordena cada linha por x: da esquerda para a direita, ou da direita para a
/// esquerda no modo de leitura RTL.
List<Rect> ordenarLeitura(List<Rect> caixas, {required bool rtl}) {
  if (caixas.isEmpty) return const [];
  final alturaMedia = caixas.fold<double>(0, (s, r) => s + r.height) / caixas.length;
  final porY = [...caixas]..sort((a, b) => a.center.dy.compareTo(b.center.dy));
  final linhas = <List<Rect>>[];
  for (final r in porY) {
    final linha = linhas.isEmpty ? null : linhas.last;
    final mesmaLinha = linha != null &&
        (r.center.dy - linha.first.center.dy).abs() < alturaMedia / 2;
    if (mesmaLinha) {
      linha.add(r);
    } else {
      linhas.add([r]);
    }
  }
  return [
    for (final linha in linhas)
      ...(linha..sort((a, b) => rtl
          ? b.center.dx.compareTo(a.center.dx)
          : a.center.dx.compareTo(b.center.dx))),
  ];
}

/// Converte uma caixa da página original para o espaço do conteúdo do spread
/// em escala 1 (mesma altura para as páginas do spread, como em [fitContentSize]).
Rect caixaNoConteudo(
  BubbleBox caixa, {
  required int paginaNoSpread,
  required List<Size> tamanhosPaginas,
  required Size conteudo,
}) {
  var deslocamento = 0.0;
  for (var j = 0; j < paginaNoSpread; j++) {
    deslocamento += tamanhosPaginas[j].width / tamanhosPaginas[j].height * conteudo.height;
  }
  final escala = conteudo.height / tamanhosPaginas[paginaNoSpread].height;
  return Rect.fromLTRB(
    deslocamento + caixa.x0 * escala,
    caixa.y0 * escala,
    deslocamento + caixa.x1 * escala,
    caixa.y1 * escala,
  );
}

/// Transformação que centraliza [caixa] (em escala 1 do conteúdo) na tela e a
/// amplia para caber com [margem] de folga. A ampliação respeita os limites
/// do zoom ([SpreadGeometry.minScale] a [SpreadGeometry.maxScale]).
PageTransform transformaParaCaixa(
  SpreadGeometry g,
  Rect caixa, {
  double margem = 0.9,
}) {
  final ajuste = [
    g.viewport.width * margem / caixa.width,
    g.viewport.height * margem / caixa.height,
  ].reduce((a, b) => a < b ? a : b);
  final s = ajuste.clamp(SpreadGeometry.minScale, SpreadGeometry.maxScale).toDouble();
  final base = g.baseRect;
  final dx = g.viewport.width / 2 - (base.left + caixa.center.dx) * s;
  final dy = g.viewport.height / 2 - (base.top + caixa.center.dy) * s;
  return g.clamp(PageTransform(scale: s, dx: dx, dy: dy));
}
