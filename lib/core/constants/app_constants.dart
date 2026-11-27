/// Constantes globais do Komi.
abstract final class AppConstants {
  static const appName = 'Komi';
  static const databaseName = 'komi';

  /// Extensões de imagem aceitas como páginas (seção 2.3).
  static const imageExtensions = {'.jpg', '.jpeg', '.png', '.webp'};

  /// Extensões de arquivos compactados aceitos (seção 2.3).
  static const archiveExtensions = {'.cbz', '.cbr'};

  /// Quantidade máxima de estados anteriores mantidos por obra para
  /// recuperação de progresso (RF-010).
  static const maxStateHistoryPerComic = 20;

  /// Velocidade padrão do Bubble Zoom (0 = lenta, 1 = rápida).
  static const defaultBubbleZoomSpeed = 0.5;
}
