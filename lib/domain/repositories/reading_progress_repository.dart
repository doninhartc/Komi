import '../entities/reading_progress.dart';

/// Contrato do progresso de leitura (RF-010, RF-011).
abstract interface class ReadingProgressRepository {
  Future<ReadingProgress?> get(int comicId);
  Stream<ReadingProgress?> watch(int comicId);

  /// Progresso de todas as obras (ordenações e indicadores da biblioteca).
  Stream<List<ReadingProgress>> watchAll();

  /// Progresso de todas as obras, para "Continuar lendo" (RF-002).
  Stream<List<ReadingProgress>> watchRecent({int limit = 20});

  /// Grava o progresso e registra um snapshot no histórico de estados.
  Future<void> save(ReadingProgress progress);

  /// Estados anteriores, do mais recente para o mais antigo.
  Future<List<ReadingStateSnapshot>> stateHistory(int comicId, {int limit});

  /// Marca um snapshot como inválido após falha de validação.
  Future<void> invalidateSnapshot(int snapshotId);

  Future<PageViewState?> getPageState(int comicId, int page);
  Future<void> savePageState(PageViewState state);

  /// Registra uma abertura da obra no histórico (RF-025).
  Future<void> recordOpening(int comicId);
}
