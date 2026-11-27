import '../enums/reading_direction.dart';

enum TapAction { previous, toggleControls, next }

/// Divide a largura em três zonas (30% | 40% | 30%). O centro alterna os
/// controles (RF-006); as bordas navegam respeitando a direção de leitura:
/// em RTL, a borda esquerda avança.
TapAction tapActionFor(double x, double width, ReadingDirection direction) {
  if (width <= 0) return TapAction.toggleControls;
  final f = x / width;
  if (f >= 0.3 && f <= 0.7) return TapAction.toggleControls;
  final leftEdge = f < 0.3;
  final forward = direction == ReadingDirection.ltr ? !leftEdge : leftEdge;
  return forward ? TapAction.next : TapAction.previous;
}
