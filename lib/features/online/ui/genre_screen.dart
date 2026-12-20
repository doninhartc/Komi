import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/online/showcase.dart';
import '../../../shared/icons/komi_icon.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import 'showcase_detail.dart';
import 'web_providers.dart';

/// Gêneros do Explorar: nome em português → nome no AniList (inglês).
const genres = <(String, String)>[
  ('Ação', 'Action'),
  ('Aventura', 'Adventure'),
  ('Romance', 'Romance'),
  ('Fantasia', 'Fantasy'),
  ('Comédia', 'Comedy'),
  ('Drama', 'Drama'),
  ('Terror', 'Horror'),
  ('Esportes', 'Sports'),
  ('Ficção científica', 'Sci-Fi'),
  ('Cotidiano', 'Slice of Life'),
  ('Sobrenatural', 'Supernatural'),
  ('Mistério', 'Mystery'),
  ('Psicológico', 'Psychological'),
  ('Mecha', 'Mecha'),
];

/// Obras de um gênero (AniList). Tocar numa obra abre os detalhes com
/// "Buscar nas suas fontes".
class GenreScreen extends ConsumerWidget {
  const GenreScreen({super.key, required this.label, required this.genre});
  final String label;
  final String genre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ShowcaseQuery(ShowcaseKind.genero, genre: genre, limit: 40);
    final dados = ref.watch(showcaseItemsProvider(q));
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: switch (dados) {
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        AsyncError(:final error) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(showcaseItemsProvider(q)),
        ),
        AsyncData(:final value) when value.isEmpty => const EmptyState(
          icon: Icons.search_off,
          title: 'Nada por aqui',
          message: 'Não achei obras deste gênero agora.',
        ),
        AsyncData(:final value) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 140,
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            childAspectRatio:
                0.52 /
                (1 +
                    (MediaQuery.textScalerOf(context).scale(14) / 14 - 1).clamp(
                          0.0,
                          1.5,
                        ) *
                        0.35),
          ),
          itemCount: value.length,
          itemBuilder: (context, i) => InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => showShowcaseDetail(context, value[i]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ColoredBox(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      child: value[i].coverUrl == null
                          ? const KomiIcon(Icons.menu_book_outlined)
                          : Image.network(
                              value[i].coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const KomiIcon(Icons.broken_image_outlined),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value[i].title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}
