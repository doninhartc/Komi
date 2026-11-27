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
