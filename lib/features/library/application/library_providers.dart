import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';

/// Todas as obras da biblioteca, reativo.
final allComicsProvider = StreamProvider<List<Comic>>(
  (ref) => ref.watch(comicRepositoryProvider).watchAll(),
);
