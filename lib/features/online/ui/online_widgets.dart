import 'package:flutter/material.dart';

import '../../../data/online/mangadex_client.dart';

/// Capa de uma obra online, com o selo ONLINE.
class OnlineCover extends StatelessWidget {
  const OnlineCover({super.key, required this.manga, this.radius = 8});
  final OnlineManga manga;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: 'Capa de ${manga.title}, obra online',
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: manga.coverUrl == null
                    ? const Icon(Icons.menu_book_outlined)
                    : Image.network(
                        manga.coverUrl!,
                        headers: MangaDexClient.headers,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'ONLINE',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Atribuição obrigatória: de onde vêm as obras.
class MangaDexAttribution extends StatelessWidget {
  const MangaDexAttribution({super.key, this.url});
  final String? url;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      url == null ? 'Fonte: MangaDex (mangadex.org)' : 'Fonte: MangaDex · $url',
      style: Theme.of(context).textTheme.bodySmall,
    ),
  );
}
