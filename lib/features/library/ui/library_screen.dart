import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../domain/usecases/library_query.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../../shared/widgets/comic_views.dart';
import '../../series/ui/series_grid_tile.dart';
import 'comic_actions_sheet.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../scanner/ui/scan_status_banner.dart';
import '../application/library_providers.dart';
import 'filter_sheet.dart';
import '../../../shared/widgets/error_view.dart';

/// Biblioteca local (RF-001).
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late final _search = TextEditingController(
    text: ref.read(libraryQueryProvider).search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(libraryQueryProvider);
    final notifier = ref.read(libraryQueryProvider.notifier);
    final items = ref.watch(libraryItemsProvider);
    final total = ref.watch(allComicsProvider).value?.length ?? 0;

    // A AppBar vem da área LOCAL (LocalShell); aqui ficam pesquisa e
    // controles da biblioteca.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: notifier.setSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar por título',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.search.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar pesquisa',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _search.clear();
                              notifier.setSearch('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Badge(
                isLabelVisible: query.activeFilterCount > 0,
                label: Text('${query.activeFilterCount}'),
                child: IconButton(
                  tooltip: 'Filtros',
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => showFilterSheet(context),
                ),
              ),
              PopupMenuButton<Object>(
                tooltip: 'Ordenar e agrupar',
                icon: const Icon(Icons.sort),
                onSelected: (v) => v is LibrarySort
                    ? notifier.setSort(v)
                    : notifier.setGroupSeries(!query.groupSeries),
                itemBuilder: (_) => [
                  for (final s in LibrarySort.values)
                    CheckedPopupMenuItem<Object>(
                      value: s,
                      checked: s == query.sort,
                      child: Text(s.label),
                    ),
                  const PopupMenuDivider(),
                  CheckedPopupMenuItem<Object>(
                    value: 'group',
                    checked: query.groupSeries,
                    child: const Text('Agrupar séries'),
                  ),
                ],
              ),
              IconButton(
                tooltip: query.viewMode == LibraryViewMode.grid
                    ? 'Ver em lista'
                    : 'Ver em grade',
                icon: Icon(
                  query.viewMode == LibraryViewMode.grid
                      ? Icons.view_list_outlined
                      : Icons.grid_view_outlined,
                ),
                onPressed: () => notifier.setViewMode(
                  query.viewMode == LibraryViewMode.grid
                      ? LibraryViewMode.list
                      : LibraryViewMode.grid,
                ),
              ),
            ],
          ),
        ),
        const ScanStatusBanner(),
        Expanded(
          child: items.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(allComicsProvider),
            ),
            data: (list) {
              if (total == 0) {
                return EmptyState(
                  icon: Icons.folder_open_outlined,
                  title: 'Nenhuma obra cadastrada',
                  message:
                      'Adicione uma pasta com seus quadrinhos e escaneie '
                      'para montar a biblioteca.',
                  action: FilledButton.icon(
                    onPressed: () => context.push(Routes.folders),
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: const Text('Adicionar pasta'),
                  ),
                );
              }
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: 'Nada encontrado',
                  message: 'Nenhuma obra corresponde à pesquisa e aos filtros.',
                  action: TextButton(
                    onPressed: () {
                      _search.clear();
                      notifier
                        ..setSearch('')
                        ..clearFilters();
                    },
                    child: const Text('Limpar pesquisa e filtros'),
                  ),
                );
              }
              final entries =
                  ref.watch(libraryEntriesProvider).value ??
                  [for (final i in list) ComicEntry(i)];
              return query.viewMode == LibraryViewMode.grid
                  ? _Grid(entries: entries)
                  : _List(entries: entries);
            },
          ),
        ),
      ],
    );
  }
}

void _openComic(BuildContext context, LibraryItem item) =>
    context.push(Routes.comic(item.comic.id));

void _openSeries(BuildContext context, SeriesEntry s) =>
    context.push(Routes.series(s.seriesId));

class _Grid extends StatelessWidget {
  const _Grid({required this.entries});
  final List<LibraryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: comicGridDelegate,
      itemCount: entries.length,
      itemBuilder: (context, i) => switch (entries[i]) {
        ComicEntry(:final item) => GestureDetector(
          onLongPress: () => showComicActions(context, item.comic),
          child: ComicGridTile(
            comic: item.comic,
            progress: item.progress?.progressPercent,
            onTap: () => _openComic(context, item),
          ),
        ),
        final SeriesEntry s => SeriesGridTile(
          entry: s,
          onTap: () => _openSeries(context, s),
        ),
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.entries});
  final List<LibraryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: entries.length,
      itemBuilder: (context, i) => switch (entries[i]) {
        ComicEntry(:final item) => GestureDetector(
          onLongPress: () => showComicActions(context, item.comic),
          child: ComicListTile(
            comic: item.comic,
            progress: item.progress?.progressPercent,
            onTap: () => _openComic(context, item),
          ),
        ),
        final SeriesEntry s => ListTile(
          leading: SizedBox(
            width: 40,
            child: ComicCover(
              comic: s.items.first.comic,
              showBadges: false,
              borderRadius: 4,
            ),
          ),
          title: Text(s.name),
          subtitle: Text('Série · ${s.items.length} obras'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openSeries(context, s),
        ),
      },
    );
  }
}
