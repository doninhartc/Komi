import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../collections/ui/add_to_collection_sheet.dart';
import '../application/library_providers.dart';
import '../../../shared/icons/komi_icon.dart';

/// Ações rápidas de uma obra (toque longo na biblioteca).
Future<void> showComicActions(BuildContext context, Comic comic) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          _Actions(comicId: comic.id, fallback: comic, parent: context),
    );

class _Actions extends ConsumerWidget {
  const _Actions({
    required this.comicId,
    required this.fallback,
    required this.parent,
  });
  final int comicId;
  final Comic fallback;

  /// Contexto da tela de origem: o da folha deixa de valer ao fechá-la.
  final BuildContext parent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comic = ref.watch(comicByIdProvider(comicId)).value ?? fallback;
    final repo = ref.read(comicRepositoryProvider);
    // Rolável: em telas baixas (ou na horizontal) os itens não cabem.
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                comic.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: comic.author == null ? null : Text(comic.author!),
            ),
            const Divider(height: 1),
            if (comic.isAvailable)
              ListTile(
                leading: const KomiIcon(Icons.chrome_reader_mode_outlined),
                title: const Text('Ler'),
                onTap: () {
                  Navigator.pop(context);
                  parent.push(Routes.reader(comic.id));
                },
              ),
            SwitchListTile(
              secondary: KomiIcon(
                comic.isFavorite ? Icons.favorite : Icons.favorite_border,
              ),
              title: const Text('Favorito'),
              value: comic.isFavorite,
              onChanged: (v) => repo.setFavorite(comic.id, v),
            ),
            SwitchListTile(
              secondary: KomiIcon(
                comic.isReadLater
                    ? Icons.watch_later
                    : Icons.watch_later_outlined,
              ),
              title: const Text('Ler depois'),
              value: comic.isReadLater,
              onChanged: (v) => repo.setReadLater(comic.id, v),
            ),
            ListTile(
              leading: const KomiIcon(Icons.collections_bookmark_outlined),
              title: const Text('Coleções…'),
              onTap: () {
                Navigator.pop(context);
                showAddToCollectionSheet(parent, comic.id);
              },
            ),
            ListTile(
              leading: const KomiIcon(Icons.info_outline),
              title: const Text('Detalhes'),
              onTap: () {
                Navigator.pop(context);
                parent.push(Routes.comic(comic.id));
              },
            ),
          ],
        ),
      ),
    );
  }
}
