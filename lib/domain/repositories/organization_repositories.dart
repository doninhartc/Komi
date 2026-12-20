import '../entities/comic.dart';
import '../entities/organization.dart';

abstract interface class CollectionRepository {
  Stream<List<ComicCollection>> watchAll();
  Stream<ComicCollection?> watchById(int id);

  /// Obras da coleção na ordem definida pelo usuário.
  Stream<List<Comic>> watchComics(int collectionId);

  /// Ids das coleções que contêm a obra.
  Stream<Set<int>> watchCollectionIdsOf(int comicId);

  Future<int> create(String name, {String? description});
  Future<void> update(int id, {required String name, String? description});
  Future<void> delete(int id);

  /// Adiciona ao fim da coleção; ignora obras que já estão nela.
  Future<void> addComics(int collectionId, List<int> comicIds);
  Future<void> removeComic(int collectionId, int comicId);

  /// Grava a nova ordem (lista completa de ids).
  Future<void> reorder(int collectionId, List<int> comicIds);
}

abstract interface class SeriesRepository {
  /// Retorna o id da série com esse nome (sem diferenciar caixa), criando-a
  /// se necessário.
  Future<int> ensure(String name);

  Stream<List<SeriesSummary>> watchAll();
  Stream<SeriesSummary?> watchById(int id);
  Future<void> rename(int id, String name);

  /// Remove séries sem nenhuma obra.
  Future<void> deleteEmpty();
}

abstract interface class BookmarkRepository {
  Stream<List<Bookmark>> watchForComic(int comicId);
  Future<int> add(int comicId, int page, {String? title, String? note});
  Future<void> update(int id, {String? title, String? note});
  Future<void> delete(int id);
}

abstract interface class CropRepository {
  Stream<List<PageCrop>> watchAll();
  Stream<List<PageCrop>> watchForComic(int comicId);
  Future<List<PageCrop>> getForComic(int comicId);
  Future<int> add(int comicId, int page, String imagePath);

  /// Remove o registro e o arquivo do recorte.
  Future<void> delete(PageCrop crop);
}

abstract interface class HistoryRepository {
  /// Obras abertas, da mais recente para a mais antiga (uma por obra).
  Stream<List<HistoryEntry>> watchRecent({int limit = 200});
  Future<void> removeComic(int comicId);

  /// Desfaz [removeComic]: devolve a obra ao histórico com a data original.
  Future<void> restore(int comicId, DateTime openedAt);

  /// Limpa o histórico de aberturas. Progresso e marcadores são mantidos.
  Future<void> clear();
}
