import '../../core/extensions/string_extensions.dart';
import '../../core/utils/natural_sort.dart';
import '../entities/comic.dart';
import '../entities/reading_progress.dart';
import '../enums/source_type.dart';

enum LibraryViewMode { grid, list }

enum LibrarySort {
  titleAsc('Título (A–Z)'),
  titleDesc('Título (Z–A)'),
  recentlyAdded('Adicionados recentemente'),
  recentlyRead('Lidos recentemente'),
  progress('Progresso');

  const LibrarySort(this.label);
  final String label;
}

/// Filtros da biblioteca (RF-001). Dentro de um mesmo grupo valem como "ou";
/// entre grupos, como "e". Ex.: Favoritos + CBZ + CBR = favoritos em CBZ ou CBR.
enum LibraryFilter {
  favorites('Favoritos', _Group.flag),
  readLater('Ler depois', _Group.flag),
  unavailable('Indisponíveis', _Group.flag),
  completed('Concluídas', _Group.completion),
  notCompleted('Não concluídas', _Group.completion),
  cbz('CBZ', _Group.format),
  cbr('CBR', _Group.format),
  folder('Pastas de imagens', _Group.format);

  const LibraryFilter(this.label, this._group);
  final String label;
  final _Group _group;

  static List<LibraryFilter> get statusFilters =>
      values.where((f) => f._group != _Group.format).toList();
  static List<LibraryFilter> get formatFilters =>
      values.where((f) => f._group == _Group.format).toList();
}

enum _Group { flag, completion, format }

class LibraryQuery {
  const LibraryQuery({
    this.search = '',
    this.filters = const {},
    this.sort = LibrarySort.titleAsc,
    this.viewMode = LibraryViewMode.grid,
    this.folderId,
    this.groupSeries = false,
  });

  final String search;
  final Set<LibraryFilter> filters;
  final LibrarySort sort;

  /// Grade por padrão (RF-001).
  final LibraryViewMode viewMode;

  /// Restringe a uma pasta da biblioteca (seção "Minhas pastas").
  final int? folderId;

  /// Agrupa obras da mesma série em um único item (RF-001, RF-027).
  final bool groupSeries;

  int get activeFilterCount => filters.length + (folderId != null ? 1 : 0);

  LibraryQuery copyWith({
    String? search,
    Set<LibraryFilter>? filters,
    LibrarySort? sort,
    LibraryViewMode? viewMode,
    int? Function()? folderId,
    bool? groupSeries,
  }) => LibraryQuery(
    search: search ?? this.search,
    filters: filters ?? this.filters,
    sort: sort ?? this.sort,
    viewMode: viewMode ?? this.viewMode,
    folderId: folderId != null ? folderId() : this.folderId,
    groupSeries: groupSeries ?? this.groupSeries,
  );
}

/// Obra com seu progresso, para exibição.
class LibraryItem {
  const LibraryItem(this.comic, this.progress);
  final Comic comic;
  final ReadingProgress? progress;

  double get percent => progress?.progressPercent ?? 0;
}

bool _matches(LibraryFilter f, Comic c) => switch (f) {
  LibraryFilter.favorites => c.isFavorite,
  LibraryFilter.readLater => c.isReadLater,
  LibraryFilter.unavailable => !c.isAvailable,
  LibraryFilter.completed => c.isCompleted,
  LibraryFilter.notCompleted => !c.isCompleted,
  LibraryFilter.cbz => c.sourceType == SourceType.localCbz,
  LibraryFilter.cbr => c.sourceType == SourceType.localCbr,
  LibraryFilter.folder => c.sourceType == SourceType.localFolder,
};

/// Aplica busca (sem diferenciar maiúsculas, acentos), filtros e ordenação.
List<LibraryItem> applyLibraryQuery(
  List<Comic> comics,
  Map<int, ReadingProgress> progress,
  LibraryQuery q,
) {
  final query = q.search.normalizedForSearch();
  final groups = <_Group, List<LibraryFilter>>{};
  for (final f in q.filters) {
    groups.putIfAbsent(f._group, () => []).add(f);
  }

  bool accept(Comic c) {
    if (q.folderId != null && c.libraryFolderId != q.folderId) return false;
    if (query.isNotEmpty &&
        !c.title.normalizedForSearch().contains(query) &&
        !(c.originalTitle?.normalizedForSearch().contains(query) ?? false)) {
      return false;
    }
    for (final entry in groups.entries) {
      final ok = entry.key == _Group.flag
          ? entry.value.every((f) => _matches(f, c))
          : entry.value.any((f) => _matches(f, c));
      if (!ok) return false;
    }
    return true;
  }

  final items = [
    for (final c in comics)
      if (accept(c)) LibraryItem(c, progress[c.id]),
  ];

  int byTitle(LibraryItem a, LibraryItem b) =>
      naturalCompare(a.comic.title, b.comic.title);
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);

  items.sort(switch (q.sort) {
    LibrarySort.titleAsc => byTitle,
    LibrarySort.titleDesc => (a, b) => byTitle(b, a),
    LibrarySort.recentlyAdded => (a, b) {
      final c = b.comic.createdAt.compareTo(a.comic.createdAt);
      return c != 0 ? c : b.comic.id.compareTo(a.comic.id);
    },
    LibrarySort.recentlyRead => (a, b) {
      final c = (b.progress?.lastReadAt ?? epoch).compareTo(
        a.progress?.lastReadAt ?? epoch,
      );
      return c != 0 ? c : byTitle(a, b);
    },
    LibrarySort.progress => (a, b) {
      final c = b.percent.compareTo(a.percent);
      return c != 0 ? c : byTitle(a, b);
    },
  });
  return items;
}

/// Item exibido na biblioteca quando as séries estão agrupadas (RF-001,
/// RF-027).
sealed class LibraryEntry {
  const LibraryEntry();
}

final class ComicEntry extends LibraryEntry {
  const ComicEntry(this.item);
  final LibraryItem item;
}

final class SeriesEntry extends LibraryEntry {
  const SeriesEntry({
    required this.seriesId,
    required this.name,
    required this.items,
  });
  final int seriesId;
  final String name;

  /// Obras da série ordenadas pelo número (e título como desempate).
  final List<LibraryItem> items;
}

/// Agrupa em um único item as obras de uma mesma série com pelo menos
/// [minSize] obras no resultado. O grupo ocupa a posição da primeira obra.
List<LibraryEntry> groupBySeries(
  List<LibraryItem> items,
  Map<int, String> seriesNames, {
  int minSize = 2,
}) {
  final bySeries = <int, List<LibraryItem>>{};
  for (final i in items) {
    final s = i.comic.seriesId;
    if (s != null && seriesNames.containsKey(s)) {
      bySeries.putIfAbsent(s, () => []).add(i);
    }
  }
  final grouped = {
    for (final e in bySeries.entries)
      if (e.value.length >= minSize) e.key: e.value,
  };

  final entries = <LibraryEntry>[];
  final emitted = <int>{};
  for (final i in items) {
    final s = i.comic.seriesId;
    if (s != null && grouped.containsKey(s)) {
      if (emitted.add(s)) {
        final members = [...grouped[s]!]
          ..sort((a, b) {
            final na = a.comic.seriesNumber, nb = b.comic.seriesNumber;
            if (na != null && nb != null && na != nb) return na.compareTo(nb);
            if ((na == null) != (nb == null)) return na == null ? 1 : -1;
            return naturalCompare(a.comic.title, b.comic.title);
          });
        entries.add(
          SeriesEntry(seriesId: s, name: seriesNames[s]!, items: members),
        );
      }
    } else {
      entries.add(ComicEntry(i));
    }
  }
  return entries;
}
