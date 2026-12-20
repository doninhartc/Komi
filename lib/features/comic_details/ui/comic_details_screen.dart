import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../online/ui/web_browser_screen.dart';
import '../../../app/theme/colors.dart';
import '../../../domain/usecases/comic_file_rules.dart' show cleanTitle;
import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/enums/source_type.dart';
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
import '../../../shared/icons/komi_icon.dart';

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
    await ref.read(removeComicProvider)(comic.id);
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

        final pagina = progress == null ? null : progress.currentPage + 1;
        final iniciada = progress != null && progress.progressPercent > 0;
        final novo =
            comic.isAvailable &&
            !iniciada &&
            DateTime.now().difference(comic.createdAt).inDays < 7;
        final isWeb = comic.sourceType == SourceType.web;
        final ctaTexto = isWeb
            ? 'Continuar no site'
            : iniciada
            ? 'Continuar · pág. $pagina de ${comic.pageCount}'
            : 'Ler';

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            actions: [
              IconButton(
                tooltip: 'Editar informações',
                icon: const KomiIcon(Icons.edit_outlined),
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
            padding: EdgeInsets.zero,
            children: [
              // Cabeçalho com a capa desfocada ao fundo, que some no fundo da tela.
              Stack(
                children: [
                  if (comic.coverPath != null) ...[
                    // Capa desfocada ao fundo, cortada no tamanho do cabeçalho
                    // (o desfoque não vaza para baixo) e coberta por um degradê
                    // que termina na cor sólida da tela, sem faixa nem borda.
                    Positioned.fill(
                      child: ClipRect(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(
                            sigmaX: 28,
                            sigmaY: 28,
                            tileMode: TileMode.clamp,
                          ),
                          child: Opacity(
                            opacity: 0.55,
                            child: Image.file(
                              File(comic.coverPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              scheme.surface.withValues(alpha: 0.7),
                              scheme.surface,
                              scheme.surface,
                            ],
                            stops: const [0, 0.55, 0.9, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
                      16,
                      28,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black54,
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            width: 140,
                            child: ComicCover(
                              comic: comic,
                              progress: progress?.progressPercent,
                              borderRadius: 12,
                              showNewLabel: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cleanTitle(comic.title),
                                style: text.titleLarge,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (comic.originalTitle != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  comic.originalTitle!,
                                  style: text.bodyMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    isWeb
                                        ? 'Site · ${Uri.tryParse(comic.sourcePath)?.host ?? ''}'
                                        : '${formatLabel(comic.sourceType)} · ${comic.pageCount} páginas',
                                    style: text.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (novo)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.tertiary,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        'Novidade',
                                        style: text.labelSmall?.copyWith(
                                          color: scheme.onTertiary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (iniciada) ...[
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: (progress.progressPercent / 100)
                                        .clamp(0, 1),
                                    minHeight: 6,
                                    color: KomiColors.red,
                                    backgroundColor:
                                        scheme.surfaceContainerHighest,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${progress.progressPercent.round()}% lido',
                                  style: text.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: comic.isAvailable
                            ? () async {
                                if (!isWeb) {
                                  context.push(Routes.reader(comic.id));
                                  return;
                                }
                                final u = await ref
                                    .read(webShortcutsProvider)
                                    .lastRead(comic);
                                if (context.mounted) {
                                  context.push(
                                    Routes.web,
                                    extra: WebOpenArgs(
                                      u ?? comic.sourcePath,
                                      title: comic.title,
                                      comicId: comic.id,
                                    ),
                                  );
                                }
                              }
                            : null,
                        icon: const KomiIcon(Icons.chrome_reader_mode_outlined),
                        label: Text(ctaTexto),
                      ),
                    ),
                    if (!comic.isAvailable) ...[
                      const SizedBox(height: 16),
                      Card(
                        color: scheme.errorContainer,
                        child: ListTile(
                          leading: KomiIcon(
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
                    const SizedBox(height: 12),
                    // Três ações lado a lado, com o mesmo peso.
                    Row(
                      children: [
                        Expanded(
                          child: _ActionToggle(
                            icon: comic.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            label: 'Favorito',
                            selected: comic.isFavorite,
                            onTap: () =>
                                repo.setFavorite(comic.id, !comic.isFavorite),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ActionToggle(
                            icon: comic.isReadLater
                                ? Icons.watch_later
                                : Icons.watch_later_outlined,
                            label: 'Ler depois',
                            selected: comic.isReadLater,
                            onTap: () =>
                                repo.setReadLater(comic.id, !comic.isReadLater),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ActionToggle(
                            icon: comic.isCompleted
                                ? Icons.task_alt
                                : Icons.radio_button_unchecked,
                            label: 'Concluída',
                            selected: comic.isCompleted,
                            onTap: () =>
                                repo.setCompleted(comic.id, !comic.isCompleted),
                          ),
                        ),
                      ],
                    ),
                    if (comic.description != null) ...[
                      const SizedBox(height: 16),
                      Text(comic.description!, style: text.bodyMedium),
                    ],
                    const SizedBox(height: 16),
                    _SectionCard(
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        leading: const KomiIcon(Icons.info_outline),
                        title: const Text('Informações'),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          12,
                        ),
                        expandedAlignment: Alignment.centerLeft,
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FileSize(comic: comic),
                          _Info('Formato', formatLabel(comic.sourceType)),
                          _Info(
                            'Adicionada em',
                            MaterialLocalizations.of(context)
                                .formatMediumDate(comic.createdAt),
                          ),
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
                          _Info('Local', comic.sourcePath, selectable: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _SeriesAndCollections(comic: comic),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const KomiIcon(Icons.bookmark_border, size: 20),
                                const SizedBox(width: 8),
                                Text('Marcadores', style: text.titleMedium),
                              ],
                            ),
                            const SizedBox(height: 4),
                            BookmarkList(
                              comicId: comic.id,
                              shrinkWrap: true,
                              onOpen: (page) => comic.isAvailable
                                  ? context.push(
                                      Routes.reader(comic.id, page: page),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _CropsSection(comicId: comic.id),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Botão compacto de alternância: ícone em cima e rótulo curto embaixo.
class _ActionToggle extends StatelessWidget {
  const _ActionToggle({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KomiIcon(
                  icon,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloco com fundo levemente mais claro que a tela e cantos arredondados.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Tamanho do arquivo (obras locais).
class _FileSize extends StatelessWidget {
  const _FileSize({required this.comic});
  final Comic comic;

  @override
  Widget build(BuildContext context) => FutureBuilder<int?>(
    future: () async {
      try {
        final f = File(comic.sourcePath);
        return await f.exists() ? await f.length() : null;
      } catch (_) {
        return null;
      }
    }(),
    builder: (context, snap) {
      final b = snap.data;
      if (b == null) return const SizedBox.shrink();
      final mb = b / 1024 / 1024;
      return _Info(
        'Tamanho',
        mb >= 1 ? '${mb.toStringAsFixed(1)} MB' : '${(b / 1024).round()} KB',
      );
    },
  );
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
            avatar: const KomiIcon(Icons.layers_outlined, size: 18),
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
              avatar: const KomiIcon(Icons.add, size: 18),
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
