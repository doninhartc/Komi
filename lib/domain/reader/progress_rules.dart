import 'dart:math' as math;

import '../entities/reading_progress.dart';

/// Percentual lido a partir da página mais avançada (RF-010).
double progressPercent(int highestPage, int pageCount) {
  if (pageCount <= 0) return 0;
  return ((highestPage + 1) / pageCount * 100).clamp(0, 100).toDouble();
}

/// Novo progresso após exibir [visiblePages] (índices em ordem de leitura).
/// A conclusão da obra NÃO é alterada aqui (RN-012).
ReadingProgress advanceProgress({
  required int comicId,
  required ReadingProgress? previous,
  required List<int> visiblePages,
  required int pageCount,
  required DateTime now,
  double zoomScale = 1,
  double panX = 0,
  double panY = 0,
}) {
  final current = visiblePages.reduce(math.min);
  final highest = math
      .max(previous?.highestPage ?? 0, visiblePages.reduce(math.max))
      .clamp(0, math.max(0, pageCount - 1))
      .toInt();
  return ReadingProgress(
    comicId: comicId,
    currentPage: current,
    highestPage: highest,
    progressPercent: progressPercent(highest, pageCount),
    zoomScale: zoomScale,
    panX: panX,
    panY: panY,
    lastReadAt: now,
    updatedAt: now,
  );
}

/// Resultado da recuperação da posição inicial.
class StartPosition {
  const StartPosition(
    this.page, {
    this.invalidSnapshotIds = const [],
    this.recovered = false,
  });

  final int page;

  /// Estados anteriores que se mostraram inválidos e devem ser marcados.
  final List<int> invalidSnapshotIds;

  /// Verdadeiro se veio de um estado anterior, e não do progresso atual.
  final bool recovered;
}

/// Decide em que página abrir (RF-010, RN-010):
/// 1. o último estado salvo, se válido;
/// 2. senão, o estado válido anterior mais recente;
/// 3. senão, a primeira página.
/// Sem mensagens ao usuário; os demais dados da obra são preservados.
StartPosition resolveStartPage({
  required ReadingProgress? progress,
  required List<ReadingStateSnapshot> history,
  required int pageCount,
}) {
  bool valid(int p) => p >= 0 && p < pageCount;
  if (progress == null) return const StartPosition(0);
  if (valid(progress.currentPage)) return StartPosition(progress.currentPage);

  final invalid = <int>[];
  for (final snap in history) {
    if (!snap.isValid) continue;
    if (valid(snap.page)) {
      return StartPosition(
        snap.page,
        invalidSnapshotIds: invalid,
        recovered: true,
      );
    }
    invalid.add(snap.id);
  }
  return StartPosition(0, invalidSnapshotIds: invalid, recovered: true);
}
