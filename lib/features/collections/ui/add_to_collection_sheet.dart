import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../application/collection_providers.dart';
import 'collection_name_dialog.dart';
import '../../../shared/icons/komi_icon.dart';

/// Marca/desmarca as coleções de uma obra (RF-026).
Future<void> showAddToCollectionSheet(BuildContext context, int comicId) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _Sheet(comicId: comicId),
    );

class _Sheet extends ConsumerWidget {
  const _Sheet({required this.comicId});
  final int comicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider).value ?? const [];
    final selected =
        ref.watch(collectionIdsOfComicProvider(comicId)).value ?? const {};
    final repo = ref.read(collectionRepositoryProvider);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Coleções',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in collections)
                    CheckboxListTile(
                      title: Text(c.name),
                      subtitle: Text(
                        '${c.comicCount} obra${c.comicCount == 1 ? '' : 's'}',
                      ),
                      value: selected.contains(c.id),
                      onChanged: (v) => v == true
                          ? repo.addComics(c.id, [comicId])
                          : repo.removeComic(c.id, comicId),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const KomiIcon(Icons.add),
              title: const Text('Nova coleção'),
              onTap: () async {
                final name = await showCollectionNameDialog(context);
                if (name == null) return;
                final id = await repo.create(name);
                await repo.addComics(id, [comicId]);
              },
            ),
          ],
        ),
      ),
    );
  }
}
