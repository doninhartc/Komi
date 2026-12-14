import 'dart:ui';

import '../../../core/vision/classic_bubble_detector.dart';
import '../../../domain/reader/reader_models.dart';
import 'view_math.dart';

/// Ordem de leitura de uma página e os balões cuja posição na ordem é
/// duvidosa (RF-017). [incertas] guarda índices de [ordem].
class OrdemLeitura {
  const OrdemLeitura(this.ordem, this.incertas);
  final List<Rect> ordem;
  final Set<int> incertas;
}

/// Ordem de leitura dos balões de uma página (RF-015).
///
/// Agrupa por linha (centro vertical dentro de metade da altura média) e
/// ordena cada linha por x: da esquerda para a direita, ou da direita para a
/// esquerda no modo de leitura RTL.
List<Rect> ordenarLeitura(List<Rect> caixas, {required bool rtl}) =>
    ordenarLeituraComIncerteza(caixas, rtl: rtl).ordem;

/// Como [ordenarLeitura], marcando como incertos os vizinhos na ordem que estão na zona
/// cinzenta entre "mesma linha" e "linhas diferentes": diferença vertical
/// entre 25% e 75% da altura média. Aí a ordem esquerda/direita contra
/// cima/baixo é um palpite (RF-017).
OrdemLeitura ordenarLeituraComIncerteza(
  List<Rect> caixas, {
  required bool rtl,
}) {
  if (caixas.isEmpty) return const OrdemLeitura([], {});
  final alturaMedia =
      caixas.fold<double>(0, (s, r) => s + r.height) / caixas.length;
  final porY = [...caixas]..sort((a, b) => a.center.dy.compareTo(b.center.dy));
  final linhas = <List<Rect>>[];
  for (final r in porY) {
    final linha = linhas.isEmpty ? null : linhas.last;
    final mesmaLinha =
        linha != null &&
        (r.center.dy - linha.first.center.dy).abs() < alturaMedia / 2;
    if (mesmaLinha) {
      linha.add(r);
    } else {
      linhas.add([r]);
    }
  }
  final ordem = [
    for (final linha in linhas)
      ...(linha..sort(
        (a, b) => rtl
            ? b.center.dx.compareTo(a.center.dx)
            : a.center.dx.compareTo(b.center.dx),
      )),
  ];
  // Só vizinhos na ordem de leitura: um balão perdido em outro canto da
  // página não torna a ordem duvidosa.
  final incertas = <int>{};
  for (var i = 0; i + 1 < ordem.length; i++) {
    final dy = (ordem[i].center.dy - ordem[i + 1].center.dy).abs();
    if (dy > alturaMedia * 0.25 && dy < alturaMedia * 0.75) {
      incertas
        ..add(i)
        ..add(i + 1);
    }
  }
  return OrdemLeitura(ordem, incertas);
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
    deslocamento +=
        tamanhosPaginas[j].width / tamanhosPaginas[j].height * conteudo.height;
  }
  final escala = conteudo.height / tamanhosPaginas[paginaNoSpread].height;
  return Rect.fromLTRB(
    deslocamento + caixa.x0 * escala,
    caixa.y0 * escala,
    deslocamento + caixa.x1 * escala,
    caixa.y1 * escala,
  );
}

/// Inverso de [caixaNoConteudo] para um ponto: devolve a página do spread e a
/// posição na imagem original, ou `null` se o ponto cai fora das páginas.
({int pagina, Offset ponto})? pontoNaPagina(
  Offset p, {
  required List<Size> tamanhosPaginas,
  required Size conteudo,
}) {
  var deslocamento = 0.0;
  for (var i = 0; i < tamanhosPaginas.length; i++) {
    final largura =
        tamanhosPaginas[i].width / tamanhosPaginas[i].height * conteudo.height;
    if (p.dx >= deslocamento && p.dx < deslocamento + largura) {
      final escala = conteudo.height / tamanhosPaginas[i].height;
      return (
        pagina: i,
        ponto: Offset((p.dx - deslocamento) / escala, p.dy / escala),
      );
    }
    deslocamento += largura;
  }
  return null;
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
  final s = ajuste
      .clamp(SpreadGeometry.minScale, SpreadGeometry.maxScale)
      .toDouble();
  final base = g.baseRect;
  final dx = g.viewport.width / 2 - (base.left + caixa.center.dx) * s;
  final dy = g.viewport.height / 2 - (base.top + caixa.center.dy) * s;
  return g.clamp(PageTransform(scale: s, dx: dx, dy: dy));
}

/// Quanto tempo o balão fica ampliado no modo automático (RF-019).
///
/// [velocidade] vai de 0 (lenta, 8 s) a 1 (rápida, 2 s). Balões maiores que
/// um quinto da página (texto longo) ganham até 60% a mais.
Duration tempoDePermanencia(double velocidade, Rect caixa, Size conteudo) {
  final base = 8 - 6 * velocidade.clamp(0.0, 1.0);
  final fracao =
      (caixa.width * caixa.height) / (conteudo.width * conteudo.height);
  final extra = 0.6 * (fracao / 0.2).clamp(0.0, 1.0);
  return Duration(milliseconds: (base * (1 + extra) * 1000).round());
}

/// Retângulo do balão "saltando" da página: [r] crescido [fator] vezes em
/// torno do centro, sem cobrir os outros balões ([outros]) e sem sair de
/// [limite]. Se não houver espaço, cresce só até onde cabe (mínimo 1,05;
/// abaixo disso devolve o próprio [r]).
Rect balaoSaltando(Rect r, List<Rect> outros, double fator, Rect limite) {
  Rect cresce(double f) {
    final w = r.width * f, h = r.height * f;
    var b = Rect.fromCenter(center: r.center, width: w, height: h);
    // Encosta dentro do limite deslocando em vez de cortar.
    final dx = b.left < limite.left
        ? limite.left - b.left
        : (b.right > limite.right ? limite.right - b.right : 0.0);
    final dy = b.top < limite.top
        ? limite.top - b.top
        : (b.bottom > limite.bottom ? limite.bottom - b.bottom : 0.0);
    return b.shift(Offset(dx, dy));
  }

  bool livre(Rect b) => outros.every((o) => !b.overlaps(o.inflate(2)));
  for (var f = fator; f >= 1.05; f -= 0.05) {
    final b = cresce(f);
    final dentro =
        b.left >= limite.left - 0.01 &&
        b.top >= limite.top - 0.01 &&
        b.right <= limite.right + 0.01 &&
        b.bottom <= limite.bottom + 0.01;
    if (dentro && livre(b)) return b;
  }
  return r;
}

/// Ordem de leitura por proximidade (como se lê quadrinho, não como livro):
/// começa pelo balão mais próximo do canto superior de leitura de [pagina]
/// (esquerdo em LTR, direito em RTL) e segue sempre para o balão mais
/// próximo ainda não visitado.
List<Rect> ordenarPorProximidade(
  List<Rect> caixas, {
  required bool rtl,
  required Rect pagina,
}) {
  final restantes = [...caixas];
  final ordem = <Rect>[];
  var ponto = rtl ? pagina.topRight : pagina.topLeft;
  while (restantes.isNotEmpty) {
    restantes.sort(
      (a, b) => (a.center - ponto).distanceSquared.compareTo(
        (b.center - ponto).distanceSquared,
      ),
    );
    final proximo = restantes.removeAt(0);
    ordem.add(proximo);
    ponto = proximo.center;
  }
  return ordem;
}
