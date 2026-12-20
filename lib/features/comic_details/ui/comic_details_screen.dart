import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../bookmarks/ui/bookmarks_sheet.dart';
import '../../collections/application/collection_providers.dart';
import '../../collections/ui/add_to_collection_sheet.dart';
import '../../crops/ui/crops_tab.dart';
import '../../library/application/library_providers.dart';
import 'edit_metadata_sheet.dart';
import 'relink_sheet.dart';
import '../../../shared/widgets/error_view.dart';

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
    // Recortes ficam no armazenamento interno: apaga os arquivos também.
    final crops = ref.read(cropRepositoryProvider);
    for (final c in await crops.getForComic(comic.id)) {
      await crops.delete(c);
    }
    await ref.read(comicRepositoryProvider).delete(comic.id);
    await ref.read(seriesRepositoryProvider).deleteEmpty();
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
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(comicByIdProvider(comicId)),
        ),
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
                              ? () => context.push(Routes.reader(comic.id))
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
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Informações'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Info('Autor', comic.author),
                        _Info('Artista', comic.artist),
                        _Info('Editora', comic.publisher),
                        _Info('Gênero', comic.genre),
                        _Info(
                          'Volume / número',
                          comic.seriesNumber?.toString().replaceAll(
                            RegExp(r'\.0$'),
                            '',
                          ),
                        ),
                        _Info(
                          'Adicionada em',
                          MaterialLocalizations.of(context)
                              .formatMediumDate(comic.createdAt),
                        ),
                        _Info('Local', comic.sourcePath, selectable: true),
                      ],
                    ),
                  ),
                ],
              ),
              _SeriesAndCollections(comic: comic),
              const SizedBox(height: 8),
              _SectionTitle('Marcadores'),
              BookmarkList(
                comicId: comic.id,
                shrinkWrap: true,
                onOpen: (page) => comic.isAvailable
                    ? context.push(Routes.reader(comic.id, page: page))
                    : null,
              ),
              _CropsSection(comicId: comic.id),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Série e coleções da obra (RF-026, RF-027).
class _SeriesAndCollections extends ConsumerWidget {
  const _SeriesAndCollections({required this.comic});
  final Comic comic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesName = ref.watch(seriesNamesProvider).value?[comic.seriesId];
    final collectionIds =
        ref.watch(collectionIdsOfComicProvider(comic.id)).value ?? const {};
    final collections = (ref.watch(collectionsProvider).value ?? const [])
        .where((c) => collectionIds.contains(c.id))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (seriesName != null) ...[
          const _SectionTitle('Série'),
          ActionChip(
            avatar: const Icon(Icons.layers_outlined, size: 18),
            label: Text(
              comic.seriesNumber == null
                  ? seriesName
                  : '$seriesName · nº ${comic.seriesNumber.toString().replaceAll(RegExp(r'\.0$'), '')}',
            ),
            onPressed: () => context.push(Routes.series(comic.seriesId!)),
          ),
        ],
        const _SectionTitle('Coleções'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final c in collections)
              ActionChip(
                label: Text(c.name),
                onPressed: () => context.push(Routes.collection(c.id)),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(
                collections.isEmpty ? 'Adicionar a uma coleção' : 'Gerenciar',
              ),
              onPressed: () => showAddToCollectionSheet(context, comic.id),
            ),
          ],
        ),
      ],
    );
  }
}

class _CropsSection extends ConsumerWidget {
  const _CropsSection({required this.comicId});
  final int comicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crops = ref.watch(comicCropsProvider(comicId)).value ?? const [];
    if (crops.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Recortes (${crops.length})'),
        CropGrid(crops: crops, shrinkWrap: true),
      ],
    );
  }
}
