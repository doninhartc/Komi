import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../domain/usecases/library_query.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../../shared/widgets/comic_views.dart';
import '../../collections/ui/collections_tab.dart';
import '../../crops/ui/crops_tab.dart';
import '../../scanner/ui/add_comic_sheet.dart';
import '../../scanner/ui/add_drive_folder.dart';
import '../../scanner/ui/add_web_shortcut.dart';
import '../../scanner/ui/add_from_files.dart';
import '../../series/ui/series_grid_tile.dart';
import 'comic_actions_sheet.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../scanner/ui/scan_status_banner.dart';
import '../application/library_providers.dart';
import 'filter_sheet.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/icons/komi_icon.dart';

/// Biblioteca local (RF-001).
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

enum _Chip { tudo, series, colecoes, recortes }

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  _Chip _chip = _Chip.tudo;
  bool _fabExtended = true;

  late final _search = TextEditingController(
    text: ref.read(libraryQueryProvider).search,
  );

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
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
            tooltip: 'Organizar por série',
            icon: const KomiIcon(Icons.drive_file_move_outline),
            onPressed: () => context.push(Routes.organize),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'library-fab',
        onPressed: () => _chip == _Chip.colecoes
            ? createCollection(context, ref)
            : showAddSheet(context, ref),
        isExtended: _fabExtended,
        icon: const KomiIcon(Icons.add),
        label: Text(_chip == _Chip.colecoes ? 'Nova coleção' : 'Adicionar'),
      ),
      body: Column(
        children: [
          _Chips(
            selected: _chip,
            onSelected: (c) {
              if (c == null) {
                context.push(Routes.folders);
                return;
              }
              setState(() => _chip = c);
              notifier.setGroupSeries(c == _Chip.series);
            },
          ),
          if (_chip == _Chip.colecoes)
            const Expanded(child: CollectionsTab())
          else if (_chip == _Chip.recortes)
            const Expanded(child: CropsTab())
          else
            Expanded(
              // Recolhe o botão para só "+" ao rolar para baixo.
              child: NotificationListener<UserScrollNotification>(
                onNotification: (n) {
                  final extended = n.direction != ScrollDirection.reverse;
                  if (n.metrics.axis == Axis.vertical &&
                      extended != _fabExtended) {
                    setState(() => _fabExtended = extended);
                  }
                  return false;
                },
                child: _content(context, query, notifier, items, total),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    LibraryQuery query,
    LibraryQueryNotifier notifier,
    AsyncValue<List<LibraryItem>> items,
    int total,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (t) {
                    // Espera 250 ms parado antes de filtrar a biblioteca.
                    _debounce?.cancel();
                    _debounce = Timer(
                      const Duration(milliseconds: 250),
                      () => notifier.setSearch(t),
                    );
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar...',
                    prefixIcon: const KomiIcon(Icons.search),
                    suffixIcon: query.search.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar pesquisa',
                            icon: const KomiIcon(Icons.close),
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
                child: IconButton(
                  tooltip: 'Filtros',
                  icon: const KomiIcon(Icons.filter_list),
                  onPressed: () => showFilterSheet(context),
                ),
              ),
              PopupMenuButton<Object>(
                tooltip: 'Ordenar e agrupar',
                icon: const KomiIcon(Icons.sort),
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
                icon: KomiIcon(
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
                    icon: const KomiIcon(Icons.create_new_folder_outlined),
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
      padding: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        104,
      ), // espaço do botão Adicionar
      gridDelegate: comicGridDelegateFor(context),
      itemCount: entries.length,
      itemBuilder: (context, i) => switch (entries[i]) {
        ComicEntry(:final item) => GestureDetector(
          onLongPress: () => showComicActions(context, item.comic),
          child: ComicGridTile(
            comic: item.comic,
            progress: item.progress?.progressPercent,
            onTap: () => _openComic(context, item),
            onMore: () => showComicActions(context, item.comic),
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
      padding: const EdgeInsets.only(bottom: 104),
      itemCount: entries.length,
      itemBuilder: (context, i) => switch (entries[i]) {
        ComicEntry(:final item) => GestureDetector(
          onLongPress: () => showComicActions(context, item.comic),
          child: ComicListTile(
            comic: item.comic,
            progress: item.progress?.progressPercent,
            onTap: () => _openComic(context, item),
            onMore: () => showComicActions(context, item.comic),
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
          trailing: const KomiIcon(Icons.chevron_right),
          onTap: () => _openSeries(context, s),
        ),
      },
    );
  }
}

/// Filtros da Biblioteca em chips: Tudo, Séries, Coleções, Pastas e Recortes.
/// "Pastas" abre a tela de pastas (retorna `null` em [onSelected]).
class _Chips extends StatelessWidget {
  const _Chips({required this.selected, required this.onSelected});
  final _Chip selected;
  final void Function(_Chip?) onSelected;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, _Chip? value, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        // Altura de toque de 48 dp (acessibilidade).
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        avatar: icon == null ? null : KomiIcon(icon, size: 18),
        label: Text(label),
        selected: value != null && selected == value,
        onSelected: (_) => onSelected(value),
      ),
    );
    return SizedBox(
      height: 64,
      // Esmaece a borda direita: indica que há mais chips para rolar.
      child: ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          colors: [Colors.black, Colors.black, Colors.transparent],
          stops: [0, 0.9, 1],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 32, 8),
          children: [
            chip('Tudo', _Chip.tudo),
            chip('Séries', _Chip.series),
            chip('Coleções', _Chip.colecoes),
            chip('Pastas', null, icon: Icons.folder_outlined),
            chip('Recortes', _Chip.recortes),
          ],
        ),
      ),
    );
  }
}

/// Botão único "Adicionar": pasta inteira ou uma obra.
Future<void> showAddSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const KomiIcon(Icons.create_new_folder_outlined),
              title: const Text('Uma pasta inteira'),
              subtitle: const Text('Escaneia e traz todas as obras dela'),
              onTap: () {
                Navigator.pop(sheet);
                context.push(Routes.folders);
              },
            ),
            ListTile(
              leading: const KomiIcon(Icons.public),
              title: const Text('Atalho de um site'),
              subtitle: const Text('Guarda título e capa; lê no próprio site'),
              onTap: () {
                Navigator.pop(sheet);
                showAddWebShortcut(context, ref);
              },
            ),
            ListTile(
              leading: const KomiIcon(Icons.folder_shared_outlined),
              title: const Text('Pasta do Google Drive'),
              subtitle: const Text('Abra a pasta e marque todos de uma vez'),
              onTap: () async {
                Navigator.pop(sheet);
                // O Drive não deixa escolher uma pasta inteira (o Android só
                // oferece isso a outros apps): o jeito é marcar os arquivos.
                final r = await showDialog<String>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: const Text('Pasta do Google Drive'),
                    content: const Text(
                      'O Google Drive não deixa escolher uma pasta inteira. '
                      'Abra a pasta dele, segure um arquivo e toque em '
                      '"Selecionar tudo" (ou marque só os que quiser). '
                      'O Komi copia todos de uma vez.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d, 'pasta'),
                        child: const Text('Outro app (pasta)'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(d, 'arquivos'),
                        child: const Text('Abrir o Drive'),
                      ),
                    ],
                  ),
                );
                if (!context.mounted || r == null) return;
                if (r == 'arquivos') {
                  await addComicFromFiles(context, ref);
                } else {
                  await addFolderFromDrive(context, ref);
                }
              },
            ),
            ListTile(
              leading: const KomiIcon(Icons.cloud_download_outlined),
              title: const Text('Obras do Drive ou de arquivos'),
              subtitle: const Text('Marque vários de uma vez'),
              onTap: () {
                Navigator.pop(sheet);
                addComicFromFiles(context, ref);
              },
            ),
            ListTile(
              leading: const KomiIcon(Icons.folder_open_outlined),
              title: const Text('Uma obra de uma pasta'),
              onTap: () {
                Navigator.pop(sheet);
                addComicManually(context, ref);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
