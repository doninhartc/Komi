import 'comic.dart';

/// Coleção personalizada (RF-026).
class ComicCollection {
  const ComicCollection({
    required this.id,
    required this.name,
    required this.createdAt,
    this.description,
    this.comicCount = 0,
    this.preview = const [],
  });

  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final int comicCount;

  /// Primeiras obras, para a capa da coleção.
  final List<Comic> preview;
}

/// Série com a quantidade de obras (RF-027).
class SeriesSummary {
  const SeriesSummary({
    required this.id,
    required this.name,
    this.description,
    this.comicCount = 0,
  });
  final int id;
  final String name;
  final String? description;
  final int comicCount;
}

/// Marcador com anotação opcional (RF-028). Página com índice a partir de 0.
class Bookmark {
  const Bookmark({
    required this.id,
    required this.comicId,
    required this.page,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.note,
  });

  final int id;
  final int comicId;
  final int page;
  final String? title;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Recorte de página salvo pelo usuário (RF-029).
class PageCrop {
  const PageCrop({
    required this.id,
    required this.comicId,
    required this.page,
    required this.imagePath,
    required this.createdAt,
  });

  final int id;
  final int comicId;
  final int page;
  final String imagePath;
  final DateTime createdAt;
}

/// Última abertura de uma obra (RF-025).
class HistoryEntry {
  const HistoryEntry({
    required this.comic,
    required this.openedAt,
    this.currentPage,
  });
  final Comic comic;
  final DateTime openedAt;
  final int? currentPage;
}
