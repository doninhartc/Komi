import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../domain/usecases/library_query.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../scanner/ui/scan_status_banner.dart';
import '../application/library_providers.dart';
import 'filter_sheet.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca'),
        actions: [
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
          PopupMenuButton<LibrarySort>(
            tooltip: 'Ordenar',
            icon: const Icon(Icons.sort),
            initialValue: query.sort,
            onSelected: notifier.setSort,
            itemBuilder: (_) => [
              for (final s in LibrarySort.values)
                CheckedPopupMenuItem(
                  value: s,
                  checked: s == query.sort,
                  child: Text(s.label),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Pastas e escaneamento',
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => context.push(Routes.folders),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: query.activeFilterCount > 0,
                  label: Text('${query.activeFilterCount}'),
                  child: IconButton.filledTonal(
                    tooltip: 'Filtros',
                    icon: const Icon(Icons.filter_list),
                    onPressed: () => showFilterSheet(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          const ScanStatusBanner(),
          Expanded(
            child: items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erro ao carregar: $e')),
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
                    message:
                        'Nenhuma obra corresponde à pesquisa e aos filtros.',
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
                return query.viewMode == LibraryViewMode.grid
                    ? _Grid(items: list)
                    : _List(items: list);
              },
            ),
          ),
        ],
      ),
    );
  }
}

void _open(BuildContext context, LibraryItem item) =>
    context.push(Routes.comic(item.comic.id));

class _Grid extends StatelessWidget {
  const _Grid({required this.items});
  final List<LibraryItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.52,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => ComicGridTile(
        comic: items[i].comic,
        progress: items[i].progress?.progressPercent,
        onTap: () => _open(context, items[i]),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items});
  final List<LibraryItem> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: items.length,
      itemBuilder: (context, i) => ComicListTile(
        comic: items[i].comic,
        progress: items[i].progress?.progressPercent,
        onTap: () => _open(context, items[i]),
      ),
    );
  }
}
