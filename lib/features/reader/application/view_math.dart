import 'dart:math' as math;
import 'dart:ui';

import '../../../domain/enums/fit_mode.dart';
import '../../../domain/reader/reader_models.dart';

/// Geometria de um spread na tela (RF-008).
///
/// O conteúdo (páginas lado a lado, mesma altura) tem tamanho [content] em
/// escala 1. Ele é centralizado no [viewport] quando cabe e alinhado ao topo/
/// esquerda quando excede. A transformação aplicada é `translate(dx, dy) ·
/// scale(s)` sobre o retângulo base [baseRect].
class SpreadGeometry {
  SpreadGeometry({required this.viewport, required this.content});

  final Size viewport;
  final Size content;

  static const minScale = 1.0;
  static const maxScale = 5.0;

  Rect get baseRect => Rect.fromLTWH(
    content.width < viewport.width ? (viewport.width - content.width) / 2 : 0,
    content.height < viewport.height
        ? (viewport.height - content.height) / 2
        : 0,
    content.width,
    content.height,
  );

  /// Ajusta a transformação para que o conteúdo nunca deixe faixas vazias
  /// desnecessárias: centraliza o eixo que cabe e limita o que excede.
  PageTransform clamp(PageTransform t) {
    final s = t.scale.clamp(minScale, maxScale).toDouble();
    final b = baseRect;
    double axis(double offset, double base, double size, double view) {
      final scaled = size * s;
      if (scaled <= view) return (view - scaled) / 2 - base * s;
      final min = view - (base * s + scaled);
      final max = -base * s;
      return offset.clamp(min, max).toDouble();
    }

    return PageTransform(
      scale: s,
      dx: axis(t.dx, b.left, b.width, viewport.width),
      dy: axis(t.dy, b.top, b.height, viewport.height),
    );
  }

  /// Transformação inicial (escala 1, ajustada).
  PageTransform get identity =>
      clamp(const PageTransform(scale: 1, dx: 0, dy: 0));

  /// Verdadeiro se, na transformação [t], o conteúdo excede a tela no eixo
  /// horizontal (há para onde arrastar a imagem).
  bool overflowsX(PageTransform t) =>
      content.width * t.scale > viewport.width + 0.5;
  bool overflowsY(PageTransform t) =>
      content.height * t.scale > viewport.height + 0.5;

  /// Zoom mantendo fixo o ponto [focal] da tela.
  PageTransform zoomAround(PageTransform from, double newScale, Offset focal) {
    final s = newScale.clamp(minScale, maxScale).toDouble();
    final px = (focal.dx - from.dx) / from.scale;
    final py = (focal.dy - from.dy) / from.scale;
    return clamp(
      PageTransform(scale: s, dx: focal.dx - px * s, dy: focal.dy - py * s),
    );
  }

  /// Ampliação adaptativa do toque duplo (RF-008): preenche a tela no eixo
  /// que sobra; se isso ampliar pouco, usa 2×.
  double adaptiveScale() {
    final fill = math.max(
      viewport.width / content.width,
      viewport.height / content.height,
    );
    return (fill < 1.6 ? 2.0 : fill).clamp(minScale, maxScale).toDouble();
  }
}

/// Tamanho do spread em escala 1 conforme o ajuste (RF-008).
///
/// [pageSizes] são as dimensões originais (pixels) das páginas do spread.
/// As páginas ficam lado a lado com a mesma altura.
Size fitContentSize({
  required List<Size> pageSizes,
  required Size viewport,
  required FitMode fit,
  required double devicePixelRatio,
}) {
  final aspect = pageSizes.fold<double>(
    0,
    (sum, s) => sum + s.width / s.height,
  );
  switch (fit) {
    case FitMode.page:
      return viewport.width / viewport.height > aspect
          ? Size(viewport.height * aspect, viewport.height)
          : Size(viewport.width, viewport.width / aspect);
    case FitMode.width:
      return Size(viewport.width, viewport.width / aspect);
    case FitMode.height:
      return Size(viewport.height * aspect, viewport.height);
    case FitMode.original:
      // 1:1 — um pixel da imagem por pixel físico da tela.
      final h =
          pageSizes.map((s) => s.height).reduce(math.max) / devicePixelRatio;
      return Size(h * aspect, h);
  }
}
