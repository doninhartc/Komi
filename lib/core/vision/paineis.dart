import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;

/// Quadros de uma página, achados pelos espaços (calhas) entre eles.
///
/// É uma árvore de cortes (XY-cut): uma página é cortada em faixas empilhadas
/// ([empilhados] = true), cada faixa em colunas lado a lado, e assim por
/// diante, até não haver mais calha. As folhas são os quadros.
class Painel {
  const Painel(this.area, {this.filhos = const [], this.empilhados = true});

  /// Retângulo em pixels da página original.
  final Rect area;

  /// Pedaços em que este foi cortado, em ordem de cima para baixo (se
  /// [empilhados]) ou da esquerda para a direita.
  final List<Painel> filhos;
  final bool empilhados;

  bool get folha => filhos.isEmpty;

  /// Mesma árvore com cada retângulo convertido por [f] (ex.: da página para
  /// o espaço do conteúdo na tela).
  Painel mapear(Rect Function(Rect) f) => Painel(
    f(area),
    empilhados: empilhados,
    filhos: [for (final x in filhos) x.mapear(f)],
  );

  /// Folhas na ordem de leitura: faixas de cima para baixo; colunas na
  /// direção de leitura ([rtl] = da direita para a esquerda).
  List<Painel> folhasEmOrdem({required bool rtl}) {
    if (folha) return [this];
    final ordem = !empilhados && rtl ? filhos.reversed : filhos;
    return [for (final f in ordem) ...f.folhasEmOrdem(rtl: rtl)];
  }
}

/// Segmenta a página em quadros. Devolve `null` se não achou calhas (página
/// de arte sangrada: um quadro só).
///
/// Trabalha numa cópia pequena em tons de cinza. Calha = linha (ou coluna)
/// quase toda branca (ou preta), com espessura mínima.
Painel? segmentarPaineis(img.Image pagina, {int larguraAnalise = 320}) {
  final escala = pagina.width / larguraAnalise;
  final pequena = img.copyResize(
    pagina,
    width: larguraAnalise,
    interpolation: img.Interpolation.average,
  );
  final w = pequena.width, h = pequena.height;
  final cinza = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = pequena.getPixel(x, y);
      cinza[y * w + x] = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b)
          .round()
          .clamp(0, 255);
    }
  }

  // Calha clara (quase todo quadrinho) ou escura; a arte sangrada pode tomar
  // a moldura da página, então a cor não sai da moldura: testa as duas.
  Painel? melhorResultado;
  var melhorFolhas = 1;
  for (final (cor, tolerancia) in [(245, 17), (8, 20)]) {
    final r = _cortar(cinza, w, h, escala, cor, tolerancia);
    final n = r?.folhasEmOrdem(rtl: false).length ?? 1;
    if (n > melhorFolhas) {
      melhorFolhas = n;
      melhorResultado = r;
    }
  }
  return melhorResultado;
}

Painel? _cortar(
  Uint8List cinza,
  int w,
  int h,
  double escala,
  int cor,
  int tolerancia,
) {
  const fracaoCalha = 0.97;
  final espessura = math.max(2, (h * 0.006).round()); // calha mínima

  bool linhaVazia(int y, int x0, int x1) {
    var n = 0;
    for (var x = x0; x < x1; x++) {
      if ((cinza[y * w + x] - cor).abs() <= tolerancia) n++;
    }
    return n >= fracaoCalha * (x1 - x0);
  }

  bool colunaVazia(int x, int y0, int y1) {
    var n = 0;
    for (var y = y0; y < y1; y++) {
      if ((cinza[y * w + x] - cor).abs() <= tolerancia) n++;
    }
    return n >= fracaoCalha * (y1 - y0);
  }

  /// Pedaços [início, fim) de [a, b) separados por calhas de ao menos
  /// [espessura]; margens nas pontas são aparadas.
  List<(int, int)> pedacos(int a, int b, bool Function(int) vazio) {
    final res = <(int, int)>[];
    var i = a;
    while (i < b) {
      while (i < b && vazio(i)) {
        i++;
      }
      final ini = i;
      var fim = i;
      while (i < b) {
        if (!vazio(i)) {
          i++;
          fim = i;
          continue;
        }
        var j = i;
        while (j < b && vazio(j)) {
          j++;
        }
        if (j - i >= espessura || j >= b) break; // calha de verdade (ou margem)
        i = j; // vazio curto dentro do quadro (ex.: balão branco)
      }
      if (fim > ini) res.add((ini, fim));
    }
    return res;
  }

  Painel? corta(int x0, int y0, int x1, int y1, int nivel) {
    Rect area(int a, int b, int c, int d) =>
        Rect.fromLTRB(a * escala, b * escala, c * escala, d * escala);
    if (nivel > 6 || x1 - x0 < w * 0.08 || y1 - y0 < h * 0.05) return null;
    final faixas = pedacos(y0, y1, (y) => linhaVazia(y, x0, x1));
    if (faixas.length > 1) {
      return Painel(
        area(x0, y0, x1, y1),
        empilhados: true,
        filhos: [
          for (final (a, b) in faixas)
            corta(x0, a, x1, b, nivel + 1) ?? Painel(area(x0, a, x1, b)),
        ],
      );
    }
    final colunas = pedacos(x0, x1, (x) => colunaVazia(x, y0, y1));
    if (colunas.length > 1) {
      return Painel(
        area(x0, y0, x1, y1),
        empilhados: false,
        filhos: [
          for (final (a, b) in colunas)
            corta(a, y0, b, y1, nivel + 1) ?? Painel(area(a, y0, b, y1)),
        ],
      );
    }
    // Sem corte neste nível; se aparar margens mudou algo, tenta de novo dentro.
    if (faixas.length == 1 && colunas.length == 1) {
      final (fa, fb) = faixas.first;
      final (ca, cb) = colunas.first;
      if ((fa, fb, ca, cb) != (y0, y1, x0, x1) && nivel < 6) {
        return corta(ca, fa, cb, fb, nivel + 1);
      }
    }
    return null;
  }

  final raiz = corta(0, 0, w, h, 0);
  if (raiz == null || raiz.folha) return null;
  return raiz;
}
