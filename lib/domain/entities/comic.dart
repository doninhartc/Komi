import '../enums/source_type.dart';

/// Obra cadastrada na biblioteca (seção 14.1).
class Comic {
  const Comic({
    required this.id,
    required this.title,
    required this.sourceType,
    required this.sourcePath,
    required this.sourceIdentifier,
    required this.createdAt,
    required this.updatedAt,
    this.originalTitle,
    this.description,
    this.coverPath,
    this.fingerprint,
    this.seriesId,
    this.seriesNumber,
    this.libraryFolderId,
    this.author,
    this.artist,
    this.publisher,
    this.genre,
    this.pageCount = 0,
    this.isFavorite = false,
    this.isReadLater = false,
    this.isAvailable = true,
    this.isCompleted = false,
  });

  final int id;
  final String title;
  final String? originalTitle;
  final String? description;

  /// Caminho da miniatura de capa no cache interno do aplicativo.
  final String? coverPath;

  final SourceType sourceType;

  /// Caminho absoluto (local) ou id do arquivo (Drive).
  final String sourcePath;

  /// Identificador único da origem, usado no controle de duplicidade.
  final String sourceIdentifier;

  /// Impressão digital do conteúdo, usada para revincular uma obra que mudou
  /// de lugar (RF-005).
  final String? fingerprint;

  final int? seriesId;

  /// Número da obra dentro da série (ex.: volume 3), se conhecido.
  final double? seriesNumber;

  /// Pasta da biblioteca em que a obra foi encontrada.
  final int? libraryFolderId;

  final String? author;
  final String? artist;
  final String? publisher;
  final String? genre;
  final int pageCount;
  final bool isFavorite;
  final bool isReadLater;
  final bool isAvailable;

  /// Conclusão manual, independente do percentual (RN-012).
  final bool isCompleted;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Substitui os metadados editáveis pelo usuário (RF-004). Diferente de
  /// [copyWith], aceita `null` para apagar um campo.
  Comic withEditedMetadata({
    required String title,
    required String? originalTitle,
    required String? description,
    required String? author,
    required String? artist,
    required String? publisher,
    required String? genre,
    required int? seriesId,
    required double? seriesNumber,
  }) {
    return Comic(
      id: id,
      title: title,
      originalTitle: originalTitle,
      description: description,
      coverPath: coverPath,
      sourceType: sourceType,
      sourcePath: sourcePath,
      sourceIdentifier: sourceIdentifier,
      fingerprint: fingerprint,
      seriesId: seriesId,
      seriesNumber: seriesNumber,
      libraryFolderId: libraryFolderId,
      author: author,
      artist: artist,
      publisher: publisher,
      genre: genre,
      pageCount: pageCount,
      isFavorite: isFavorite,
      isReadLater: isReadLater,
      isAvailable: isAvailable,
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Comic copyWith({
    String? title,
    String? originalTitle,
    String? description,
    String? coverPath,
    SourceType? sourceType,
    String? sourcePath,
    String? sourceIdentifier,
    String? fingerprint,
    int? seriesId,
    double? seriesNumber,
    int? libraryFolderId,
    String? author,
    String? artist,
    String? publisher,
    String? genre,
    int? pageCount,
    bool? isFavorite,
    bool? isReadLater,
    bool? isAvailable,
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return Comic(
      id: id,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      description: description ?? this.description,
      coverPath: coverPath ?? this.coverPath,
      sourceType: sourceType ?? this.sourceType,
      sourcePath: sourcePath ?? this.sourcePath,
      sourceIdentifier: sourceIdentifier ?? this.sourceIdentifier,
      fingerprint: fingerprint ?? this.fingerprint,
      seriesId: seriesId ?? this.seriesId,
      seriesNumber: seriesNumber ?? this.seriesNumber,
      libraryFolderId: libraryFolderId ?? this.libraryFolderId,
      author: author ?? this.author,
      artist: artist ?? this.artist,
      publisher: publisher ?? this.publisher,
      genre: genre ?? this.genre,
      pageCount: pageCount ?? this.pageCount,
      isFavorite: isFavorite ?? this.isFavorite,
      isReadLater: isReadLater ?? this.isReadLater,
      isAvailable: isAvailable ?? this.isAvailable,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Dados para cadastrar uma nova obra (sem id e datas).
class ComicDraft {
  const ComicDraft({
    required this.title,
    required this.sourceType,
    required this.sourcePath,
    required this.sourceIdentifier,
    this.originalTitle,
    this.description,
    this.coverPath,
    this.fingerprint,
    this.seriesId,
    this.seriesNumber,
    this.libraryFolderId,
    this.author,
    this.artist,
    this.publisher,
    this.genre,
    this.pageCount = 0,
  });

  final String title;
  final SourceType sourceType;
  final String sourcePath;
  final String sourceIdentifier;
  final String? originalTitle;
  final String? description;
  final String? coverPath;
  final String? fingerprint;
  final int? seriesId;
  final double? seriesNumber;
  final int? libraryFolderId;
  final String? author;
  final String? artist;
  final String? publisher;
  final String? genre;
  final int pageCount;
}
