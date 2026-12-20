import '../repositories/comic_repository.dart';
import '../repositories/organization_repositories.dart';

/// Remove uma obra da biblioteca. O banco vem primeiro, numa operação só
/// (a obra e, por cascata, marcadores, progresso e recortes); só depois os
/// arquivos internos (capa e recortes). Assim uma falha no meio nunca deixa
/// uma obra apontando para arquivos já apagados. O arquivo original nunca é
/// tocado (RN-007).
class RemoveComic {
  RemoveComic({
    required this.comics,
    required this.crops,
    required this.series,
    required this.deleteFile,
  });

  final ComicRepository comics;
  final CropRepository crops;
  final SeriesRepository series;

  /// Apaga um arquivo interno do app; falhas aqui são ignoradas.
  final Future<void> Function(String path) deleteFile;

  Future<void> call(int comicId) async {
    final comic = await comics.getById(comicId);
    if (comic == null) return;
    final files = [
      if (comic.coverPath != null) comic.coverPath!,
      for (final c in await crops.getForComic(comicId)) c.imagePath,
    ];
    await comics.delete(comicId);
    await series.deleteEmpty();
    for (final f in files) {
      try {
        await deleteFile(f);
      } catch (_) {}
    }
  }
}
