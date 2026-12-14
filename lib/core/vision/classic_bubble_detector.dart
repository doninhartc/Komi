import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Caixa de balão em pixels da página original.
class BubbleBox {
  const BubbleBox(this.x0, this.y0, this.x1, this.y1);

  final int x0;
  final int y0;
  final int x1;
  final int y1;

  @override
  bool operator ==(Object o) =>
      o is BubbleBox && o.x0 == x0 && o.y0 == y0 && o.x1 == x1 && o.y1 == y1;

  @override
  int get hashCode => Object.hash(x0, y0, x1, y1);

  int get width => x1 - x0;
  int get height => y1 - y0;
}

/// Linha de base sem modelo (relatório da Fase 5, opção B).
///
/// Limiar de Otsu, componentes conexos claros e filtro por área, proporção e
/// preenchimento. Balões são regiões claras e compactas; fundo branco inteiro
/// vira um componente grande demais e é descartado pelo filtro de área.
class ClassicBubbleDetector {
  ClassicBubbleDetector({
    this.maxSide = 512,
    this.minAreaFraction = 0.002,
    this.maxAreaFraction = 0.4,
    this.minAspect = 0.2,
    this.maxAspect = 5,
    this.minFill = 0.45,
  });

  // shortcut: reduz a página para 512 px no maior lado, para ficar leve no
  // aparelho; balões pequenos somem em páginas grandes, subir se a precisão cair.
  final int maxSide;
  final double minAreaFraction;
  final double maxAreaFraction;
  final double minAspect;
  final double maxAspect;

  /// Fração da caixa ocupada pelo componente. Elipse ocupa ~0,78.
  final double minFill;

  List<BubbleBox> detect(img.Image page) {
    final longest = math.max(page.width, page.height);
    final scale = longest > maxSide ? maxSide / longest : 1.0;
    final w = math.max(1, (page.width * scale).round());
    final h = math.max(1, (page.height * scale).round());
    final small = scale == 1.0
        ? page
        : img.copyResize(
            page,
            width: w,
            height: h,
            interpolation: img.Interpolation.average,
          );

    final gray = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = small.getPixel(x, y);
        gray[y * w + x] = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b)
            .round()
            .clamp(0, 255);
      }
    }

    final threshold = _otsu(gray);
    final mask = Uint8List(w * h);
    for (var i = 0; i < gray.length; i++) {
      mask[i] = gray[i] > threshold ? 1 : 0;
    }

    final totalArea = w * h;
    final minArea = minAreaFraction * totalArea;
    final maxArea = maxAreaFraction * totalArea;
    final boxes = <BubbleBox>[];

    for (final c in _components(mask, w, h)) {
      final bw = c.x1 - c.x0 + 1;
      final bh = c.y1 - c.y0 + 1;
      final aspect = bw / bh;
      final fill = c.area / (bw * bh);
      if (c.area < minArea || c.area > maxArea) continue;
      if (aspect < minAspect || aspect > maxAspect) continue;
      if (fill < minFill) continue;
      boxes.add(
        BubbleBox(
          (c.x0 / scale).round(),
          (c.y0 / scale).round(),
          ((c.x1 + 1) / scale).round(),
          ((c.y1 + 1) / scale).round(),
        ),
      );
    }
    return boxes;
  }

  static int _otsu(Uint8List gray) {
    final hist = List<int>.filled(256, 0);
    for (final v in gray) {
      hist[v]++;
    }
    final total = gray.length;
    var sumAll = 0.0;
    for (var t = 0; t < 256; t++) {
      sumAll += t * hist[t];
    }
    var sumBg = 0.0;
    var wBg = 0;
    var bestVar = -1.0;
    var best = 0;
    for (var t = 0; t < 256; t++) {
      wBg += hist[t];
      if (wBg == 0) continue;
      final wFg = total - wBg;
      if (wFg == 0) break;
      sumBg += t * hist[t];
      final mBg = sumBg / wBg;
      final mFg = (sumAll - sumBg) / wFg;
      final between = wBg * wFg * (mBg - mFg) * (mBg - mFg);
      if (between > bestVar) {
        bestVar = between;
        best = t;
      }
    }
    return best;
  }

  static List<_Component> _components(Uint8List mask, int w, int h) {
    final seen = Uint8List(w * h);
    final out = <_Component>[];
    final stack = <int>[];
    for (var start = 0; start < mask.length; start++) {
      if (mask[start] == 0 || seen[start] == 1) continue;
      final c = _Component(start % w, start ~/ w);
      stack.add(start);
      seen[start] = 1;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        final x = i % w;
        final y = i ~/ w;
        c.add(x, y);
        if (x > 0) _push(mask, seen, stack, i - 1);
        if (x < w - 1) _push(mask, seen, stack, i + 1);
        if (y > 0) _push(mask, seen, stack, i - w);
        if (y < h - 1) _push(mask, seen, stack, i + w);
      }
      out.add(c);
    }
    return out;
  }

  static void _push(Uint8List mask, Uint8List seen, List<int> stack, int i) {
    if (mask[i] == 1 && seen[i] == 0) {
      seen[i] = 1;
      stack.add(i);
    }
  }
}

class _Component {
  _Component(int x, int y) : x0 = x, y0 = y, x1 = x, y1 = y;

  int x0;
  int y0;
  int x1;
  int y1;
  int area = 0;

  void add(int x, int y) {
    area++;
    if (x < x0) x0 = x;
    if (y < y0) y0 = y;
    if (x > x1) x1 = x;
    if (y > y1) y1 = y;
  }
}
