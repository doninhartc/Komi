import 'dart:math' as math;

/// Saída bruta do detector ONNX para uma caixa (pixels da página original).
class RawDetection {
  const RawDetection({
    required this.label,
    required this.score,
    required this.x0,
    required this.y0,
    required this.x1,
    required this.y1,
  });

  final int label;
  final double score;
  final double x0;
  final double y0;
  final double x1;
  final double y1;
}

/// Classes do modelo: 0 = bubble, 1 = text_bubble, 2 = text_free (texto solto, não é balão).
const _classesDeBalao = {0, 1};

/// Pós-processamento do detector (decisão da Fase 5, seção 10.4 do relatório).
///
/// Mantém só caixas de balão com score ≥ [limiarScore], ordena por score e
/// suprime as que se sobrepõem (IoU ≥ [limiarNms]) a uma caixa já mantida.
/// Com NMS 0,3 a validação deu precisão 0,93 e revocação 0,96 em 11 páginas.
List<RawDetection> filtrarBaloes(
  Iterable<RawDetection> brutas, {
  double limiarScore = 0.5,
  double limiarNms = 0.3,
}) {
  final candidatas =
      brutas
          .where(
            (d) =>
                _classesDeBalao.contains(d.label) &&
                d.score >= limiarScore &&
                d.x1 > d.x0 &&
                d.y1 > d.y0,
          )
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));
  final mantidas = <RawDetection>[];
  for (final d in candidatas) {
    if (mantidas.every((m) => _iou(d, m) < limiarNms)) mantidas.add(d);
  }
  return mantidas;
}

double _iou(RawDetection a, RawDetection b) {
  final ix = math.max(0.0, math.min(a.x1, b.x1) - math.max(a.x0, b.x0));
  final iy = math.max(0.0, math.min(a.y1, b.y1) - math.max(a.y0, b.y0));
  final inter = ix * iy;
  final uniao =
      (a.x1 - a.x0) * (a.y1 - a.y0) + (b.x1 - b.x0) * (b.y1 - b.y0) - inter;
  return uniao <= 0 ? 0 : inter / uniao;
}
