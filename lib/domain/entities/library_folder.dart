/// Diretório autorizado pelo usuário para escaneamento (RF-003).
class LibraryFolder {
  const LibraryFolder({
    required this.id,
    required this.path,
    required this.recursive,
    required this.createdAt,
    this.lastScannedAt,
  });

  final int id;
  final String path;

  /// Busca em subpastas; ativada por padrão (RN-003).
  final bool recursive;
  final DateTime createdAt;
  final DateTime? lastScannedAt;
}
