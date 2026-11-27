import '../../domain/entities/comic.dart';
import '../../domain/entities/library_folder.dart';
import '../../domain/entities/reading_progress.dart';
import '../database/app_database.dart';

/// Conversões entre linhas do Drift e entidades de domínio.

extension ComicRowMapper on ComicRow {
  Comic toEntity() => Comic(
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
    updatedAt: updatedAt,
  );
}

extension ReadingProgressRowMapper on ReadingProgressRow {
  ReadingProgress toEntity() => ReadingProgress(
    comicId: comicId,
    currentPage: currentPage,
    highestPage: highestPage,
    progressPercent: progressPercent,
    zoomScale: zoomScale,
    panX: panX,
    panY: panY,
    lastReadAt: lastReadAt,
    updatedAt: updatedAt,
  );
}

extension ReadingStateHistoryRowMapper on ReadingStateHistoryRow {
  ReadingStateSnapshot toEntity() => ReadingStateSnapshot(
    id: id,
    comicId: comicId,
    page: page,
    zoomScale: zoomScale,
    panX: panX,
    panY: panY,
    savedAt: savedAt,
    isValid: isValid,
  );
}

extension PageViewStateRowMapper on PageViewStateRow {
  PageViewState toEntity() => PageViewState(
    comicId: comicId,
    page: page,
    zoomScale: zoomScale,
    panX: panX,
    panY: panY,
  );
}

extension LibraryFolderRowMapper on LibraryFolderRow {
  LibraryFolder toEntity() => LibraryFolder(
    id: id,
    path: path,
    recursive: recursive,
    createdAt: createdAt,
    lastScannedAt: lastScannedAt,
  );
}
