import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_state.dart';
import '../application/library_providers.dart';

/// Biblioteca (RF-001). Grade, busca, filtros e escaneamento chegam na fase 2.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comics = ref.watch(allComicsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca')),
      body: comics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const EmptyState(
                icon: Icons.folder_open_outlined,
                title: 'Nenhuma obra cadastrada',
                message:
                    'A seleção de pastas e o escaneamento serão '
                    'habilitados na próxima etapa.',
              )
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => ListTile(title: Text(list[i].title)),
              ),
      ),
    );
  }
}
