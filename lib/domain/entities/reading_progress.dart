/// Progresso de leitura de uma obra (seção 14.2).
///
/// Páginas são índices iniciados em 0; a interface exibe `página + 1`.
class ReadingProgress {
  const ReadingProgress({
    required this.comicId,
    required this.currentPage,
    required this.highestPage,
    required this.progressPercent,
    required this.updatedAt,
    this.zoomScale = 1.0,
    this.panX = 0.0,
    this.panY = 0.0,
    this.lastReadAt,
  });

  final int comicId;
  final int currentPage;
  final int highestPage;

  /// Percentual de 0 a 100.
  final double progressPercent;
  final double zoomScale;
  final double panX;
  final double panY;
  final DateTime? lastReadAt;
  final DateTime updatedAt;

  ReadingProgress copyWith({
    int? currentPage,
    int? highestPage,
    double? progressPercent,
    double? zoomScale,
    double? panX,
    double? panY,
    DateTime? lastReadAt,
    DateTime? updatedAt,
  }) {
    return ReadingProgress(
      comicId: comicId,
      currentPage: currentPage ?? this.currentPage,
      highestPage: highestPage ?? this.highestPage,
      progressPercent: progressPercent ?? this.progressPercent,
      zoomScale: zoomScale ?? this.zoomScale,
      panX: panX ?? this.panX,
      panY: panY ?? this.panY,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Estado anterior salvo para recuperação (seção 14.3).
class ReadingStateSnapshot {
  const ReadingStateSnapshot({
    required this.id,
    required this.comicId,
    required this.page,
    required this.zoomScale,
    required this.panX,
    required this.panY,
    required this.savedAt,
    required this.isValid,
  });

  final int id;
  final int comicId;
  final int page;
  final double zoomScale;
  final double panX;
  final double panY;
  final DateTime savedAt;
  final bool isValid;
}

/// Zoom e posição persistidos por página (RF-008).
class PageViewState {
  const PageViewState({
    required this.comicId,
    required this.page,
    required this.zoomScale,
    required this.panX,
    required this.panY,
  });

  final int comicId;
  final int page;
  final double zoomScale;
  final double panX;
  final double panY;
}
