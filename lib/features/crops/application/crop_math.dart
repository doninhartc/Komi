import 'dart:math' as math;
import 'dart:ui';

/// Seleção de recorte em coordenadas normalizadas (0–1) da imagem.
class CropRect {
  const CropRect(this.left, this.top, this.right, this.bottom);

  /// Seleção inicial: 70% central.
  static const initial = CropRect(0.15, 0.15, 0.85, 0.85);

  final double left, top, right, bottom;
  double get width => right - left;
  double get height => bottom - top;

  Rect toRect(Rect image) => Rect.fromLTRB(
    image.left + left * image.width,
    image.top + top * image.height,
    image.left + right * image.width,
    image.top + bottom * image.height,
  );

  /// Retângulo em pixels da imagem original (inteiros, dentro dos limites).
  ({int x, int y, int width, int height}) toPixels(
    int imageWidth,
    int imageHeight,
  ) {
    final x = (left * imageWidth).round().clamp(0, imageWidth - 1);
    final y = (top * imageHeight).round().clamp(0, imageHeight - 1);
    final r = (right * imageWidth).round().clamp(x + 1, imageWidth);
    final b = (bottom * imageHeight).round().clamp(y + 1, imageHeight);
    return (x: x, y: y, width: r - x, height: b - y);
  }

  @override
  bool operator ==(Object other) =>
      other is CropRect &&
      (other.left - left).abs() < 1e-9 &&
      (other.top - top).abs() < 1e-9 &&
      (other.right - right).abs() < 1e-9 &&
      (other.bottom - bottom).abs() < 1e-9;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'CropRect($left, $top, $right, $bottom)';
}

enum CropHandle { topLeft, topRight, bottomLeft, bottomRight, move }

/// Qual alça está sob o ponto [p] (coordenadas de tela). Cantos têm
/// prioridade dentro de [radius]; dentro da seleção, move tudo.
CropHandle? hitTestCrop(
  CropRect crop,
  Rect image,
  Offset p, {
  double radius = 28,
}) {
  final r = crop.toRect(image);
  final corners = {
    CropHandle.topLeft: r.topLeft,
    CropHandle.topRight: r.topRight,
    CropHandle.bottomLeft: r.bottomLeft,
    CropHandle.bottomRight: r.bottomRight,
  };
  CropHandle? best;
  var bestDist = radius;
  corners.forEach((h, c) {
    final d = (c - p).distance;
    if (d <= bestDist) {
      best = h;
      bestDist = d;
    }
  });
  if (best != null) return best;
  return r.contains(p) ? CropHandle.move : null;
}

/// Aplica um arraste ([dx], [dy] normalizados) mantendo a seleção dentro da
/// imagem e com tamanho mínimo [minSize].
CropRect dragCrop(
  CropRect c,
  CropHandle h,
  double dx,
  double dy, {
  double minSize = 0.05,
}) {
  switch (h) {
    case CropHandle.move:
      final mx = dx.clamp(-c.left, 1 - c.right).toDouble();
      final my = dy.clamp(-c.top, 1 - c.bottom).toDouble();
      return CropRect(c.left + mx, c.top + my, c.right + mx, c.bottom + my);
    case CropHandle.topLeft:
      return CropRect(
        (c.left + dx).clamp(0, c.right - minSize).toDouble(),
        (c.top + dy).clamp(0, c.bottom - minSize).toDouble(),
        c.right,
        c.bottom,
      );
    case CropHandle.topRight:
      return CropRect(
        c.left,
        (c.top + dy).clamp(0, c.bottom - minSize).toDouble(),
        (c.right + dx).clamp(c.left + minSize, 1).toDouble(),
        c.bottom,
      );
    case CropHandle.bottomLeft:
      return CropRect(
        (c.left + dx).clamp(0, c.right - minSize).toDouble(),
        c.top,
        c.right,
        (c.bottom + dy).clamp(c.top + minSize, 1).toDouble(),
      );
    case CropHandle.bottomRight:
      return CropRect(
        c.left,
        c.top,
        (c.right + dx).clamp(c.left + minSize, 1).toDouble(),
        (c.bottom + dy).clamp(c.top + minSize, 1).toDouble(),
      );
  }
}

/// Área ocupada por uma imagem [imageSize] ajustada (contain) em [box].
Rect containRect(Size imageSize, Size box) {
  final scale = math.min(
    box.width / imageSize.width,
    box.height / imageSize.height,
  );
  final w = imageSize.width * scale, h = imageSize.height * scale;
  return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
}
