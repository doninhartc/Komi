import 'package:flutter/material.dart';

import '../../domain/entities/comic.dart';
import '../../domain/enums/source_type.dart';
import 'comic_cover.dart';

String formatLabel(SourceType t) => switch (t) {
  SourceType.localCbz => 'CBZ',
  SourceType.localCbr => 'CBR',
  SourceType.localFolder => 'Pasta',
  SourceType.drive => 'Drive',
};

/// Item da grade: capa + título.
class ComicGridTile extends StatelessWidget {
  const ComicGridTile({
    super.key,
    required this.comic,
    this.progress,
    this.onTap,
    this.width,
    this.badge,
  });

  final Comic comic;
  final double? progress;
  final VoidCallback? onTap;
  final double? width;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ComicCover(comic: comic, progress: progress, badge: badge),
            const SizedBox(height: 6),
            Text(
              comic.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Item da lista: capa pequena + título + informações.
class ComicListTile extends StatelessWidget {
  const ComicListTile({
    super.key,
    required this.comic,
    this.progress,
    this.onTap,
  });

  final Comic comic;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final details = [
      formatLabel(comic.sourceType),
      '${comic.pageCount} pág.',
      if (progress != null && progress! > 0) '${progress!.round()}%',
      if (comic.isCompleted) 'Concluída',
      if (!comic.isAvailable) 'Indisponível',
    ].join(' · ');
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 40,
        child: ComicCover(comic: comic, showBadges: false, borderRadius: 4),
      ),
      title: Text(comic.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [if (comic.author != null) comic.author!, details].join('\n'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: comic.author != null,
      trailing: comic.isFavorite ? const Icon(Icons.favorite, size: 18) : null,
    );
  }
}
