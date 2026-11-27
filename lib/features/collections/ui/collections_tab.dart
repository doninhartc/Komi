import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/organization.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/collection_providers.dart';
import 'collection_name_dialog.dart';

/// Coleções personalizadas (RF-026).
class CollectionsTab extends ConsumerWidget {
  const CollectionsTab({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await showCollectionNameDialog(context);
    if (name == null) return;
    final id = await ref.read(collectionRepositoryProvider).create(name);
    if (context.mounted) await context.push(Routes.collection(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider).value ?? const [];
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-collection',
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nova coleção'),
      ),
      body: collections.isEmpty
          ? const EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'Nenhuma coleção',
              message: 'Crie coleções para organizar suas obras do seu jeito.',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: collections.length,
              itemBuilder: (context, i) =>
                  _CollectionCard(collection: collections[i]),
            ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection});
  final ComicCollection collection;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final preview = collection.preview;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(Routes.collection(collection.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: preview.isEmpty
                    ? Center(
                        child: Icon(
                          Icons.collections_bookmark_outlined,
                          color: scheme.outline,
                          size: 40,
                        ),
                      )
                    : GridView.count(
                        crossAxisCount: 2,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 2 / 3,
                        padding: const EdgeInsets.all(4),
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        children: [
                          for (final c in preview)
                            ComicCover(
                              comic: c,
                              showBadges: false,
                              borderRadius: 4,
                            ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            collection.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
          Text(
            '${collection.comicCount} obra${collection.comicCount == 1 ? '' : 's'}',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
