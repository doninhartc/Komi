// Modelos do leitor compartilhado entre LOCAL e ONLINE (seção 3.2).

/// Referência a uma página. O leitor não sabe de onde ela vem.
sealed class PageRef {
  const PageRef();

  /// Rótulo exibido (normalmente o nome do arquivo).
  String get label;
}

/// Página em arquivo no armazenamento (pasta de imagens ou arquivo extraído).
final class FilePageRef extends PageRef {
  const FilePageRef(this.path, {required this.label});
  final String path;
  @override
  final String label;
}

/// Página remota (módulo ONLINE, Fase 8).
final class NetworkPageRef extends PageRef {
  const NetworkPageRef(
    this.url, {
    required this.label,
    this.headers = const {},
  });
  final String url;
  final Map<String, String> headers;
  @override
  final String label;
}

/// Documento aberto no leitor.
class ReaderDocument {
  const ReaderDocument({required this.title, required this.pages});
  final String title;
  final List<PageRef> pages;

  int get pageCount => pages.length;
}

/// Posição de leitura: página (índice a partir de 0) e transformação.
class ReaderPosition {
  const ReaderPosition({
    required this.page,
    this.zoomScale = 1,
    this.panX = 0,
    this.panY = 0,
  });

  final int page;
  final double zoomScale;
  final double panX;
  final double panY;
}

/// Zoom e deslocamento salvos de uma página.
class PageTransform {
  const PageTransform({
    required this.scale,
    required this.dx,
    required this.dy,
  });
  final double scale;
  final double dx;
  final double dy;
}
