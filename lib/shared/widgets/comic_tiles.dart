import 'package:flutter/material.dart';

import '../../domain/entities/comic.dart';
import '../../domain/enums/source_type.dart';
import 'comic_cover.dart';
import '../icons/komi_icon.dart';

String formatLabel(SourceType t) => switch (t) {
  SourceType.localCbz => 'CBZ',
  SourceType.localCbr => 'CBR',
  SourceType.localFolder => 'Pasta',
  SourceType.drive => 'Drive',
  SourceType.web => 'Site',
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
    this.onMore,
    this.subtitle,
  });

  final Comic comic;
  final double? progress;
  final VoidCallback? onTap;
  final double? width;

  /// Linha discreta sob o título (ex.: "54% · 12/23").
  final String? subtitle;
  final String? badge;

  /// Abre as ações da obra (⋮ sempre visível; o toque longo continua valendo).
  final VoidCallback? onMore;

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
            Stack(
              children: [
                ComicCover(comic: comic, progress: progress, badge: badge),
                if (onMore != null)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton(
                      tooltip: 'Mais ações',
                      iconSize: 18,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black38,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const KomiIcon(Icons.more_vert),
                      onPressed: onMore,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              comic.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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
    this.onMore,
  });

  final Comic comic;
  final double? progress;
  final VoidCallback? onTap;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final details = [
      formatLabel(comic.sourceType),
      if (comic.sourceType != SourceType.web) '${comic.pageCount} pág.',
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
      trailing: onMore == null
          ? (comic.isFavorite ? const KomiIcon(Icons.favorite, size: 18) : null)
          : IconButton(
              tooltip: 'Mais ações',
              icon: const KomiIcon(Icons.more_vert),
              onPressed: onMore,
            ),
    );
  }
}
