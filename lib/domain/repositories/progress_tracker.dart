import '../reader/reader_models.dart';

/// Persistência da leitura usada pelo leitor compartilhado (seção 3.2).
/// Implementações: local (`reading_progress`) e, na Fase 8, online
/// (`online_reading_progress`). O leitor nunca mistura as duas (RN-031).
abstract interface class ProgressTracker {
  /// Página inicial validada para um documento com [pageCount] páginas.
  Future<int> startPage(int pageCount);

  /// Registra a abertura (histórico — RF-025).
  Future<void> markOpened();

  /// Salva a posição atual com as páginas visíveis (RF-010, RF-011).
  Future<void> save({
    required List<int> visiblePages,
    required int pageCount,
    required PageTransform transform,
  });

  Future<PageTransform?> pageTransform(int page);
  Future<void> savePageTransform(int page, PageTransform transform);
}
