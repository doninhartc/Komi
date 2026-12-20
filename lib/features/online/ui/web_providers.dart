import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/online/mangadex_client.dart';
import '../../../data/online/showcase.dart';
import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';

final webSourcesProvider = FutureProvider<List<WebSource>>(
  (ref) => ref.watch(webRepositoryProvider).sources(),
);

final webHistoryProvider = FutureProvider<List<WebReadingHistory>>(
  (ref) => ref.watch(webRepositoryProvider).history(),
);

/// Uma fileira da vitrine (carrega quando a fileira aparece na tela).
final showcaseItemsProvider =
    FutureProvider.family<List<ShowcaseItem>, ShowcaseQuery>(
      (ref, q) => ref.watch(showcaseProvider).fetch(q, limit: q.limit),
    );

/// Destaques do MangaDex (fonte com API oficial): mais seguidas.
final mangaDexFeaturedProvider = FutureProvider<List<OnlineManga>>(
  (ref) => ref.watch(mangaDexClientProvider).featured(),
);
