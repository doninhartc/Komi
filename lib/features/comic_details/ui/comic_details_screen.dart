import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../library/application/library_providers.dart';
import 'edit_metadata_sheet.dart';
import 'relink_sheet.dart';

/// Detalhes da obra: metadados, marcações e ações de manutenção.
class ComicDetailsScreen extends ConsumerWidget {
  const ComicDetailsScreen({super.key, required this.comicId});
  final int comicId;

  Future<void> _remove(BuildContext context, WidgetRef ref, Comic comic) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover da biblioteca?'),
        content: Text(
          '"${comic.title}" sairá da biblioteca junto com o progresso e os '
          'marcadores. O arquivo original NÃO será apagado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(comicRepositoryProvider).delete(comic.id);
    if (comic.coverPath != null) {
      await ref.read(coverStoreProvider).delete(comic.coverPath!);
    }
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comicAsync = ref.watch(comicByIdProvider(comicId));
    final progress = ref.watch(progressMapProvider).value?[comicId];
    final repo = ref.read(comicRepositoryProvider);

    return comicAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$e')),
      ),
      data: (comic) {
        if (comic == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Obra não encontrada.')),
          );
        }
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Editar informações',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showEditMetadataSheet(context, comic),
              ),
              PopupMenuButton<String>(
                onSelected: (v) => switch (v) {
                  'relink' => showRelinkSheet(context, comic),
                  'remove' => _remove(context, ref, comic),
                  _ => null,
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'relink',
                    child: Text('Localizar arquivo…'),
                  ),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text('Remover da biblioteca'),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: ComicCover(
                      comic: comic,
                      progress: progress?.progressPercent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(comic.title, style: text.titleLarge),
                        if (comic.originalTitle != null) ...[
                          const SizedBox(height: 4),
                          Text(comic.originalTitle!, style: text.bodyMedium),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          [
                            formatLabel(comic.sourceType),
                            '${comic.pageCount} páginas',
                            if (progress != null)
                              '${progress.progressPercent.round()}% lido',
                          ].join(' · '),
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: comic.isAvailable
                              ? () => ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'O leitor chega na próxima etapa (Fase 3).',
                                        ),
                                      ),
                                    )
                              : null,
                          icon: const Icon(Icons.chrome_reader_mode_outlined),
                          label: Text(progress == null ? 'Ler' : 'Continuar'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!comic.isAvailable) ...[
                const SizedBox(height: 16),
                Card(
                  color: scheme.errorContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.link_off,
                      color: scheme.onErrorContainer,
                    ),
                    title: Text(
                      'Arquivo não encontrado',
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    subtitle: Text(
                      'O progresso e as informações foram preservados. '
                      'Localize o arquivo para voltar a ler.',
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    trailing: TextButton(
                      onPressed: () => showRelinkSheet(context, comic),
                      child: const Text('Localizar'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilterChip(
                    avatar: Icon(
                      comic.isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                    ),
                    label: const Text('Favorito'),
                    selected: comic.isFavorite,
                    showCheckmark: false,
                    onSelected: (v) => repo.setFavorite(comic.id, v),
                  ),
                  FilterChip(
                    avatar: Icon(
                      comic.isReadLater
                          ? Icons.watch_later
                          : Icons.watch_later_outlined,
                      size: 18,
                    ),
                    label: const Text('Ler depois'),
                    selected: comic.isReadLater,
                    showCheckmark: false,
                    onSelected: (v) => repo.setReadLater(comic.id, v),
                  ),
                  FilterChip(
                    avatar: Icon(
                      comic.isCompleted
                          ? Icons.task_alt
                          : Icons.radio_button_unchecked,
                      size: 18,
                    ),
                    label: const Text('Concluída'),
                    selected: comic.isCompleted,
                    showCheckmark: false,
                    onSelected: (v) => repo.setCompleted(comic.id, v),
                  ),
                ],
              ),
              if (comic.description != null) ...[
                const SizedBox(height: 16),
                Text(comic.description!, style: text.bodyMedium),
              ],
              const SizedBox(height: 16),
              _Info('Autor', comic.author),
              _Info('Artista', comic.artist),
              _Info('Editora', comic.publisher),
              _Info('Gênero', comic.genre),
              _Info(
                'Volume / número',
                comic.seriesNumber?.toString().replaceAll(RegExp(r'\.0$'), ''),
              ),
              _Info(
                'Adicionada em',
                MaterialLocalizations.of(context)
                    .formatMediumDate(comic.createdAt),
              ),
              _Info('Local', comic.sourcePath, selectable: true),
            ],
          ),
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value, {this.selectable = false});
  final String label;
  final String? value;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          selectable
              ? SelectableText(value!, style: text.bodyMedium)
              : Text(value!, style: text.bodyMedium),
        ],
      ),
    );
  }
}
