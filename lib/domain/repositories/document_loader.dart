import '../entities/comic.dart';
import '../reader/reader_models.dart';

/// Abre uma obra da biblioteca como documento do leitor.
abstract interface class ComicDocumentLoader {
  /// Lança [FileAccessFailure] se a origem não existir mais e
  /// [CorruptedFileFailure] se não houver páginas legíveis.
  Future<ReaderDocument> load(Comic comic);
}
