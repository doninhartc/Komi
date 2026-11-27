import 'package:flutter/material.dart';

import '../../../domain/usecases/library_query.dart';
import '../../../shared/widgets/comic_cover.dart';

/// Série agrupada na grade da biblioteca: capas empilhadas e contagem.
class SeriesGridTile extends StatelessWidget {
  const SeriesGridTile({super.key, required this.entry, required this.onTap});
  final SeriesEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(
              children: [
                // Capas de trás sugerindo a pilha de volumes.
                Positioned.fill(
                  left: 8,
                  bottom: 8,
                  child: Opacity(
                    opacity: 0.5,
                    child: ComicCover(
                      comic: entry.items.length > 1
                          ? entry.items[1].comic
                          : entry.items.first.comic,
                      showBadges: false,
                    ),
                  ),
                ),
                Positioned.fill(
                  right: 8,
                  top: 8,
                  child: ComicCover(
                    comic: entry.items.first.comic,
                    showBadges: false,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Badge(
                    backgroundColor: scheme.primary,
                    textColor: scheme.onPrimary,
                    label: Text('${entry.items.length}'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
