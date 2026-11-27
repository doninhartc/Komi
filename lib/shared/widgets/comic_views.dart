import 'package:flutter/material.dart';

import '../../domain/entities/comic.dart';
import 'comic_tiles.dart';

/// Grade de obras reutilizada pelas telas da área LOCAL.
class ComicGrid extends StatelessWidget {
  const ComicGrid({
    super.key,
    required this.comics,
    required this.onTap,
    this.onLongPress,
    this.progress = const {},
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  });

  final List<Comic> comics;
  final Map<int, double> progress;
  final void Function(Comic) onTap;
  final void Function(Comic)? onLongPress;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      gridDelegate: comicGridDelegate,
      itemCount: comics.length,
      itemBuilder: (context, i) => GestureDetector(
        onLongPress: onLongPress == null ? null : () => onLongPress!(comics[i]),
        child: ComicGridTile(
          comic: comics[i],
          progress: progress[comics[i].id],
          onTap: () => onTap(comics[i]),
        ),
      ),
    );
  }
}

const comicGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 140,
  mainAxisSpacing: 16,
  crossAxisSpacing: 12,
  childAspectRatio: 0.52,
);

/// Lista de obras reutilizada pelas telas da área LOCAL.
class ComicList extends StatelessWidget {
  const ComicList({
    super.key,
    required this.comics,
    required this.onTap,
    this.onLongPress,
    this.progress = const {},
  });

  final List<Comic> comics;
  final Map<int, double> progress;
  final void Function(Comic) onTap;
  final void Function(Comic)? onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: comics.length,
      itemBuilder: (context, i) => GestureDetector(
        onLongPress: onLongPress == null ? null : () => onLongPress!(comics[i]),
        child: ComicListTile(
          comic: comics[i],
          progress: progress[comics[i].id],
          onTap: () => onTap(comics[i]),
        ),
      ),
    );
  }
}
