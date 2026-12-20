import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/usecases/library_query.dart';
import '../../library/application/library_providers.dart';

/// "Continuar lendo": obras com progresso, mais recentes primeiro (RF-002).
final continueReadingProvider = Provider<List<LibraryItem>>((ref) {
  final comics = ref.watch(allComicsProvider).value ?? const [];
  final progress = ref.watch(progressMapProvider).value ?? const {};
  final byId = {for (final c in comics) c.id: c};
  final items = [
    for (final p in progress.values)
      if (p.lastReadAt != null &&
          byId[p.comicId] != null &&
          !byId[p.comicId]!.isCompleted)
        LibraryItem(byId[p.comicId]!, p),
  ]..sort((a, b) => b.progress!.lastReadAt!.compareTo(a.progress!.lastReadAt!));
  return items.take(20).toList();
});

final recentlyAddedProvider = StreamProvider<List<Comic>>(
  (ref) => ref.watch(comicRepositoryProvider).watchRecentlyAdded(limit: 20),
);

final favoritesProvider = StreamProvider<List<Comic>>(
  (ref) => ref.watch(comicRepositoryProvider).watchFavorites(),
);

/// Quantidade de obras por pasta da biblioteca.
final comicsPerFolderProvider = Provider<Map<int, int>>((ref) {
  final counts = <int, int>{};
  for (final c in ref.watch(allComicsProvider).value ?? const <Comic>[]) {
    final f = c.libraryFolderId;
    if (f != null) counts[f] = (counts[f] ?? 0) + 1;
  }
  return counts;
});

/// "Top 10": as obras mais abertas nos últimos 30 dias (aberturas do histórico).
final topReadProvider = StreamProvider<List<Comic>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final since = DateTime.now().subtract(const Duration(days: 30));
  return db.select(db.readingHistory).watch().map((rows) {
    final counts = <int, int>{};
    for (final r in rows) {
      if (r.openedAt.isAfter(since)) {
        counts[r.comicId] = (counts[r.comicId] ?? 0) + 1;
      }
    }
    final byId = {
      for (final c in ref.read(allComicsProvider).value ?? const <Comic>[])
        c.id: c,
    };
    final ids = counts.keys.where(byId.containsKey).toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return [for (final id in ids.take(10)) byId[id]!];
  });
});

/// Obras com "Novo volume": entraram há menos de 7 dias numa série em que o
/// leitor já tem outro volume começado.
final newVolumeIdsProvider = Provider<Set<int>>((ref) {
  final comics = ref.watch(allComicsProvider).value ?? const <Comic>[];
  final progress = ref.watch(progressMapProvider).value ?? const {};
  final started = {
    for (final c in comics)
      if (c.seriesId != null && progress[c.id]?.lastReadAt != null) c.seriesId!,
  };
  final limit = DateTime.now().subtract(const Duration(days: 7));
  return {
    for (final c in comics)
      if (c.seriesId != null &&
          started.contains(c.seriesId) &&
          c.createdAt.isAfter(limit) &&
          progress[c.id]?.lastReadAt == null)
        c.id,
  };
});
