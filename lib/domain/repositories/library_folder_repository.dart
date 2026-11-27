import '../entities/library_folder.dart';

/// Contrato dos diretórios autorizados (RF-003).
abstract interface class LibraryFolderRepository {
  Stream<List<LibraryFolder>> watchAll();
  Future<List<LibraryFolder>> getAll();

  /// Adiciona um diretório. Retorna o id existente se já estiver cadastrado.
  Future<int> add(String path, {bool recursive = true});
  Future<void> setRecursive(int id, bool recursive);
  Future<void> markScanned(int id, DateTime when);

  /// Remove o diretório da lista. As obras permanecem cadastradas.
  Future<void> remove(int id);
}
