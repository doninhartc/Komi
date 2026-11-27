import '../entities/comic.dart';

/// Contrato de acesso às obras cadastradas.
abstract interface class ComicRepository {
  /// Todas as obras, reativo, ordenadas por título.
  Stream<List<Comic>> watchAll();

  /// Obras adicionadas mais recentemente (RF-002).
  Stream<List<Comic>> watchRecentlyAdded({int limit = 20});

  /// Obras favoritas (RF-023).
  Stream<List<Comic>> watchFavorites();

  Stream<Comic?> watchById(int id);
  Future<Comic?> getById(int id);

  /// Busca pela chave de duplicidade (RN-008).
  Future<Comic?> findBySourceIdentifier(String sourceIdentifier);

  /// Busca obras com o mesmo conteúdo, para revincular (RF-005).
  Future<List<Comic>> findByFingerprint(String fingerprint);

  Future<int> count();

  /// Todas as obras de origem local, para verificar disponibilidade.
  Future<List<Comic>> getLocal();

  /// Cadastra a obra e retorna o id. Lança se [ComicDraft.sourceIdentifier]
  /// já existir; use [findBySourceIdentifier] antes.
  Future<int> insert(ComicDraft draft);

  /// Atualiza todos os campos editáveis de [comic].
  Future<void> update(Comic comic);

  Future<void> setFavorite(int id, bool value);
  Future<void> setReadLater(int id, bool value);

  /// Conclusão manual, independente do percentual (RN-012).
  Future<void> setCompleted(int id, bool value);

  /// Marca a disponibilidade da origem sem apagar dados (RN-009).
  Future<void> setAvailable(int id, bool value);

  /// Remove a obra do cadastro interno. Nunca apaga o arquivo original.
  Future<void> delete(int id);
}
