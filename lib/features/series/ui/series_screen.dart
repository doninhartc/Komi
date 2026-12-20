import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/utils/natural_sort.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../shared/widgets/comic_views.dart';
import '../../collections/ui/collection_name_dialog.dart';
import '../../library/application/library_providers.dart';
import '../../library/ui/comic_actions_sheet.dart';
import '../../../shared/icons/komi_icon.dart';

/// Obras de uma série, em ordem de número (RF-027).
final seriesComicsProvider = Provider.family<List<Comic>, int>((ref, seriesId) {
  final all = ref.watch(allComicsProvider).value ?? const [];
  return all.where((c) => c.seriesId == seriesId).toList()..sort((a, b) {
    final na = a.seriesNumber, nb = b.seriesNumber;
    if (na != null && nb != null && na != nb) return na.compareTo(nb);
    if ((na == null) != (nb == null)) return na == null ? 1 : -1;
    return naturalCompare(a.title, b.title);
  });
});

class SeriesScreen extends ConsumerWidget {
  const SeriesScreen({super.key, required this.seriesId});
  final int seriesId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(seriesNamesProvider).value?[seriesId];
    final comics = ref.watch(seriesComicsProvider(seriesId));
    final progress = ref.watch(progressMapProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: Text(series ?? 'Série'),
        actions: [
          IconButton(
            tooltip: 'Renomear série',
            icon: const KomiIcon(Icons.edit_outlined),
            onPressed: series == null
                ? null
                : () async {
                    final name = await showCollectionNameDialog(
                      context,
                      initial: series,
                      title: 'Renomear série',
                    );
                    if (name != null) {
                      await ref
                          .read(seriesRepositoryProvider)
                          .rename(seriesId, name);
                    }
                  },
          ),
        ],
      ),
      body: comics.isEmpty
          ? const Center(child: Text('Nenhuma obra nesta série.'))
          : ComicGrid(
              comics: comics,
              progress: {
                for (final e in progress.entries)
                  e.key: e.value.progressPercent,
              },
              onTap: (c) => context.push(Routes.comic(c.id)),
              onLongPress: (c) => showComicActions(context, c),
            ),
    );
  }
}
