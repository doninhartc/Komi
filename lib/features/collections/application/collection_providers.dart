import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/entities/organization.dart';

final collectionsProvider = StreamProvider<List<ComicCollection>>(
  (ref) => ref.watch(collectionRepositoryProvider).watchAll(),
);

final collectionByIdProvider = StreamProvider.family<ComicCollection?, int>(
  (ref, id) => ref.watch(collectionRepositoryProvider).watchById(id),
);

final collectionComicsProvider = StreamProvider.family<List<Comic>, int>(
  (ref, id) => ref.watch(collectionRepositoryProvider).watchComics(id),
);

final collectionIdsOfComicProvider = StreamProvider.family<Set<int>, int>(
  (ref, comicId) =>
      ref.watch(collectionRepositoryProvider).watchCollectionIdsOf(comicId),
);
