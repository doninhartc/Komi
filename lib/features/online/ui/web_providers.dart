import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/online/showcase.dart';
import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';

final webSourcesProvider = FutureProvider<List<WebSource>>(
  (ref) => ref.watch(webRepositoryProvider).sources(),
);

final webHistoryProvider = FutureProvider<List<WebReadingHistory>>(
  (ref) => ref.watch(webRepositoryProvider).history(),
);

/// Vitrine "Em cartaz" (uma consulta ao abrir o Explorar).
final showcaseItemsProvider = FutureProvider<List<ShowcaseItem>>(
  (ref) => ref.watch(showcaseProvider).nowPublishing(),
);
