import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/entities/library_folder.dart';
import '../../../domain/entities/reading_progress.dart';
import '../../../domain/usecases/library_query.dart';

/// Todas as obras da biblioteca, reativo.
final allComicsProvider = StreamProvider<List<Comic>>(
  (ref) => ref.watch(comicRepositoryProvider).watchAll(),
);

/// Progresso por obra.
final progressMapProvider = StreamProvider<Map<int, ReadingProgress>>(
  (ref) => ref
      .watch(readingProgressRepositoryProvider)
      .watchAll()
      .map((list) => {for (final p in list) p.comicId: p}),
);

final libraryFoldersProvider = StreamProvider<List<LibraryFolder>>(
  (ref) => ref.watch(libraryFolderRepositoryProvider).watchAll(),
);

final comicByIdProvider = StreamProvider.family<Comic?, int>(
  (ref, id) => ref.watch(comicRepositoryProvider).watchById(id),
);

const _viewKey = 'library.viewMode';
const _sortKey = 'library.sort';
const _groupKey = 'library.groupSeries';

/// Estado da tela da biblioteca. Modo de exibição e ordenação são
/// persistidos (RF-040); busca e filtros valem para a sessão.
class LibraryQueryNotifier extends Notifier<LibraryQuery> {
  @override
  LibraryQuery build() {
    _restore();
    return const LibraryQuery();
  }

  Future<void> _restore() async {
    final prefs = ref.read(preferencesRepositoryProvider);
    final view = LibraryViewMode.values.asNameMap()[await prefs.get(_viewKey)];
    final sort = LibrarySort.values.asNameMap()[await prefs.get(_sortKey)];
    final group = await prefs.get(_groupKey) == 'true';
    state = state.copyWith(viewMode: view, sort: sort, groupSeries: group);
  }

  void setGroupSeries(bool value) {
    state = state.copyWith(groupSeries: value);
    ref.read(preferencesRepositoryProvider).set(_groupKey, '$value');
  }

  void setSearch(String text) => state = state.copyWith(search: text);

  void toggleFilter(LibraryFilter f) {
    final next = {...state.filters};
    next.contains(f) ? next.remove(f) : next.add(f);
    state = state.copyWith(filters: next);
  }

  void setFolder(int? folderId) =>
      state = state.copyWith(folderId: () => folderId);

  void clearFilters() =>
      state = state.copyWith(filters: {}, folderId: () => null);

  void setSort(LibrarySort sort) {
    state = state.copyWith(sort: sort);
    ref.read(preferencesRepositoryProvider).set(_sortKey, sort.name);
  }

  void setViewMode(LibraryViewMode mode) {
    state = state.copyWith(viewMode: mode);
    ref.read(preferencesRepositoryProvider).set(_viewKey, mode.name);
  }
}

final libraryQueryProvider =
    NotifierProvider<LibraryQueryNotifier, LibraryQuery>(
      LibraryQueryNotifier.new,
    );

/// Resultado filtrado e ordenado para a tela da biblioteca.
final libraryItemsProvider = Provider<AsyncValue<List<LibraryItem>>>((ref) {
  final comics = ref.watch(allComicsProvider);
  final progress = ref.watch(progressMapProvider).value ?? const {};
  final query = ref.watch(libraryQueryProvider);
  return comics.whenData((list) => applyLibraryQuery(list, progress, query));
});

/// Nomes das séries por id.
final seriesNamesProvider = StreamProvider<Map<int, String>>(
  (ref) => ref
      .watch(seriesRepositoryProvider)
      .watchAll()
      .map((list) => {for (final s in list) s.id: s.name}),
);

/// Biblioteca com séries agrupadas, quando ativado.
final libraryEntriesProvider = Provider<AsyncValue<List<LibraryEntry>>>((ref) {
  final items = ref.watch(libraryItemsProvider);
  final query = ref.watch(libraryQueryProvider);
  final names = ref.watch(seriesNamesProvider).value ?? const {};
  return items.whenData(
    (list) => query.groupSeries
        ? groupBySeries(list, names)
        : [for (final i in list) ComicEntry(i)],
  );
});
