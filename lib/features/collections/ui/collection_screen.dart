import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/collection_providers.dart';
import 'collection_name_dialog.dart';
import 'comic_picker_sheet.dart';
import '../../../shared/icons/komi_icon.dart';

/// Obras de uma coleção, na ordem definida pelo usuário (RF-026).
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, required this.collectionId});
  final int collectionId;

  Future<void> _delete(BuildContext context, WidgetRef ref, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir coleção?'),
        content: Text(
          '"$name" será excluída. As obras continuam na biblioteca.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(collectionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final comics = await repo.watchComics(collectionId).first;
    await repo.delete(collectionId);
    if (context.mounted) context.pop();
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Coleção "$name" excluída'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () async {
              final id = await repo.create(name);
              await repo.addComics(id, [for (final c in comics) c.id]);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionByIdProvider(collectionId)).value;
    final comics =
        ref.watch(collectionComicsProvider(collectionId)).value ?? const [];
    final repo = ref.read(collectionRepositoryProvider);
    final name = collection?.name ?? 'Coleção';

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'rename') {
                final n = await showCollectionNameDialog(
                  context,
                  initial: name,
                  title: 'Renomear coleção',
                );
                if (n != null) {
                  await repo.update(
                    collectionId,
                    name: n,
                    description: collection?.description,
                  );
                }
              } else if (v == 'delete') {
                if (context.mounted) await _delete(context, ref, name);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Renomear')),
              PopupMenuItem(value: 'delete', child: Text('Excluir coleção')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final ids = await showComicPicker(
            context,
            exclude: {for (final c in comics) c.id},
            title: 'Adicionar a "$name"',
          );
          if (ids.isNotEmpty) await repo.addComics(collectionId, ids);
        },
        icon: const KomiIcon(Icons.add),
        label: const Text('Adicionar obras'),
      ),
      body: comics.isEmpty
          ? const EmptyState(
              icon: Icons.library_add_outlined,
              title: 'Coleção vazia',
              message: 'Adicione obras pelo botão abaixo ou pelas ações de uma obra.',
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: comics.length,
              // onReorderItem já entrega o índice final ajustado.
              onReorderItem: (from, to) {
                final ids = [for (final c in comics) c.id];
                ids.insert(to, ids.removeAt(from));
                repo.reorder(collectionId, ids);
              },
              itemBuilder: (context, i) {
                final c = comics[i];
                return ListTile(
                  key: ValueKey(c.id),
                  leading: SizedBox(
                    width: 40,
                    child: ComicCover(
                      comic: c,
                      showBadges: false,
                      borderRadius: 4,
                    ),
                  ),
                  title: Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: c.author == null ? null : Text(c.author!),
                  onTap: () => context.push(Routes.comic(c.id)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remover da coleção',
                        icon: const KomiIcon(Icons.remove_circle_outline),
                        onPressed: () => repo.removeComic(collectionId, c.id),
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: KomiIcon(Icons.drag_handle),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
