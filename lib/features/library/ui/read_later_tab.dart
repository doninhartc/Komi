import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../shared/widgets/comic_views.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/library_providers.dart';
import 'comic_actions_sheet.dart';

/// Lista "Ler depois" (RF-024), independente dos favoritos.
class ReadLaterTab extends ConsumerWidget {
  const ReadLaterTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comics = (ref.watch(allComicsProvider).value ?? const [])
        .where((c) => c.isReadLater)
        .toList();
    final progress = ref.watch(progressMapProvider).value ?? const {};
    if (comics.isEmpty) {
      return const EmptyState(
        icon: Icons.watch_later_outlined,
        title: 'Nada para ler depois',
        message: 'Toque e segure uma obra na biblioteca e ative "Ler depois".',
      );
    }
    return ComicGrid(
      comics: comics,
      progress: {
        for (final e in progress.entries) e.key: e.value.progressPercent,
      },
      onTap: (c) => context.push(Routes.comic(c.id)),
      onLongPress: (c) => showComicActions(context, c),
    );
  }
}
