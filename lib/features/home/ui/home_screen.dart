import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../library/application/library_providers.dart';

/// Tela inicial (RF-002). As seções serão preenchidas nas fases 2–4; seções
/// sem conteúdo ficam ocultas.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comics = ref.watch(allComicsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Komi')),
      body: comics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Erro ao carregar a biblioteca.\n$e')),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.auto_stories_outlined,
                title: 'Sua biblioteca está vazia',
                message:
                    'Adicione uma pasta com arquivos CBZ, CBR ou imagens '
                    'e toque em "Escanear" para começar a ler.',
                action: FilledButton.icon(
                  onPressed: () => context.go(Routes.library),
                  icon: const Icon(Icons.create_new_folder_outlined),
                  label: const Text('Adicionar pasta'),
                ),
              )
            : Center(child: Text('${list.length} obra(s) na biblioteca')),
      ),
    );
  }
}
