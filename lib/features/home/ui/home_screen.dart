import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../app/router.dart';
import '../../../app/theme/colors.dart';
import '../../../domain/usecases/comic_file_rules.dart' show cleanTitle;
import '../../../domain/entities/comic.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/comic_tiles.dart';
import '../../../shared/widgets/comic_views.dart' show textScaleOf;
import '../../../shared/widgets/empty_state.dart';
import '../../history/ui/history_tab.dart';
import '../../library/application/library_providers.dart';
import '../../scanner/ui/scan_status_banner.dart';
import '../application/home_providers.dart';
import '../../../shared/widgets/error_view.dart';

/// Tela inicial (RF-002). Seções sem conteúdo ficam ocultas.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allComicsProvider);
    final continueReading = ref.watch(continueReadingProvider);
    final recent = ref.watch(recentlyAddedProvider).value ?? const [];
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final folders = ref.watch(libraryFoldersProvider).value ?? const [];
    final counts = ref.watch(comicsPerFolderProvider);
    final progress = ref.watch(progressMapProvider).value ?? const {};
    final top = ref.watch(topReadProvider).value ?? const [];
    final history = ref.watch(historyProvider).value ?? const [];
    final newVolumes = ref.watch(newVolumeIdsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_stories,
              size: 22,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            const SizedBox(width: 8),
            const Text(
              'KOMI',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3),
            ),
          ],
        ),
        actions: [
          // Atalho de busca: abre a Biblioteca, onde fica a pesquisa.
          IconButton(
            tooltip: 'Buscar',
            icon: const Icon(Icons.search),
            onPressed: () => context.go(Routes.library),
          ),
        ],
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(allComicsProvider),
        ),
        data: (list) {
          final readLater = [
            for (final c in list)
              if (c.isReadLater) c,
          ];
          if (list.isEmpty) {
            return Column(
              children: [
                SizedBox(
                  height: MediaQuery.paddingOf(context).top + kToolbarHeight,
                ),
                const ScanStatusBanner(),
                Expanded(
                  child: EmptyState(
                    icon: Icons.auto_stories_outlined,
                    title: 'Sua biblioteca está vazia',
                    message:
                        'Adicione uma pasta com arquivos CBZ, CBR ou imagens '
                        'e toque em "Escanear" para começar a ler.',
                    action: FilledButton.icon(
                      onPressed: () => context.push(Routes.folders),
                      icon: const Icon(Icons.create_new_folder_outlined),
                      label: const Text('Adicionar pasta'),
                    ),
                  ),
                ),
              ],
            );
          }

          final heroComic = continueReading.isNotEmpty
              ? continueReading.first.comic
              : list.first;
          final outras = continueReading.skip(1).toList();
          final naoIniciadas = [
            for (final c in list)
              if (c.id != heroComic.id &&
                  c.isAvailable &&
                  !progress.containsKey(c.id))
                c,
          ].take(15).toList();

          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  // Destaque no topo, como nas telas de streaming: a obra que o
                  // usuário mais provavelmente quer abrir agora (Hick: 1 escolha).
                  _Hero(
                    comic: heroComic,
                    percent: continueReading.isNotEmpty
                        ? continueReading.first.percent
                        : null,
                    page: continueReading.isNotEmpty
                        ? (continueReading.first.progress?.currentPage ?? 0) + 1
                        : null,
                  ),
                  // Sem repetir o destaque: só as outras em andamento; se não há
                  // outras, sugere obras ainda não iniciadas.
                  if (outras.isNotEmpty)
                    _Section(
                      title: 'Continuar lendo',
                      comics: [for (final i in outras) i.comic],
                      progress: {for (final i in outras) i.comic.id: i.percent},
                      subtitles: {
                        for (final i in outras)
                          i.comic.id:
                              '${i.percent.round()}% · ${(i.progress?.currentPage ?? 0) + 1}/${i.comic.pageCount}',
                      },
                      openReader: true,
                    )
                  else if (naoIniciadas.isNotEmpty)
                    _Section(
                      title: 'Começar a ler',
                      comics: naoIniciadas,
                      progress: const {},
                    ),
                  if (top.length >= 3) _TopRow(comics: top),
                  if (recent.isNotEmpty)
                    _Section(
                      title: 'Adicionados recentemente',
                      comics: recent,
                      badges: {for (final id in newVolumes) id: 'Novo volume'},
                      progress: {
                        for (final e in progress.entries)
                          e.key: e.value.progressPercent,
                      },
                    ),
                  if (favorites.isNotEmpty)
                    _Section(
                      title: 'Favoritos',
                      comics: favorites,
                      progress: {
                        for (final e in progress.entries)
                          e.key: e.value.progressPercent,
                      },
                    ),
                  if (readLater.isNotEmpty)
                    _Section(
                      title: 'Ler depois',
                      comics: readLater.take(15).toList(),
                      progress: {
                        for (final e in progress.entries)
                          e.key: e.value.progressPercent,
                      },
                      onSeeAll: () => context.push(Routes.readLater),
                    ),
                  if (history.isNotEmpty)
                    _Section(
                      title: 'Histórico',
                      comics: [for (final h in history.take(15)) h.comic],
                      progress: {
                        for (final e in progress.entries)
                          e.key: e.value.progressPercent,
                      },
                      openReader: true,
                      onSeeAll: () => context.push(Routes.history),
                    ),
                  if (folders.isNotEmpty) ...[
                    const _SectionHeader('Minhas pastas'),
                    SizedBox(
                      height: 96 * textScaleOf(context).clamp(1.0, 1.6),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: folders.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final f = folders[i];
                          final n = counts[f.id] ?? 0;
                          return SizedBox(
                            width: 160,
                            child: Card(
                              child: InkWell(
                                onTap: () {
                                  ref
                                      .read(libraryQueryProvider.notifier)
                                      .setFolder(f.id);
                                  context.go(Routes.library);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Icon(Icons.folder_outlined),
                                      Text(
                                        p.basename(f.path),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '$n obra${n == 1 ? '' : 's'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  // "Google Drive" (RF-002) aparece quando a integração existir (Fase 6).
                ],
              ),
              // Aviso do escaneamento: fica logo abaixo da barra do topo (nunca
              // por baixo dela), e o X e o toque funcionam.
              Positioned(
                top: MediaQuery.paddingOf(context).top + kToolbarHeight,
                left: 0,
                right: 0,
                child: const ScanStatusBanner(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('Ver tudo')),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.comics,
    required this.progress,
    this.openReader = false,
    this.badges = const {},
    this.onSeeAll,
    this.subtitles = const {},
  });
  final VoidCallback? onSeeAll;
  final Map<int, String> subtitles;
  final Map<int, String> badges;
  final String title;
  final List<Comic> comics;
  final Map<int, double> progress;

  /// "Continuar lendo" abre direto no leitor; as demais, nos detalhes.
  final bool openReader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title, onSeeAll: onSeeAll),
        SizedBox(
          height: 230 + (textScaleOf(context) - 1).clamp(0.0, 1.0) * 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: comics.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => ComicGridTile(
              width: 120,
              comic: comics[i],
              progress: progress[comics[i].id],
              badge: badges[comics[i].id],
              subtitle: subtitles[comics[i].id],
              onTap: () => context.push(
                openReader
                    ? Routes.reader(comics[i].id)
                    : Routes.comic(comics[i].id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Destaque grande no topo da tela inicial.
class _Hero extends StatelessWidget {
  const _Hero({required this.comic, this.percent, this.page});
  final Comic comic;
  final double? percent;
  final int? page;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final text = Theme.of(context).textTheme;
    final started = percent != null;
    // O banner sobe por trás da barra do topo (KOMI) e do relógio do sistema.
    final topo = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return SizedBox(
      height: 300 + topo,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (comic.coverPath != null)
            Image.file(
              File(comic.coverPath!),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  bg.withValues(alpha: 0.75),
                  Colors.transparent,
                  bg.withValues(alpha: 0.6),
                  bg,
                ],
                stops: const [0, 0.25, 0.7, 1],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cleanTitle(comic.title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (started) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (percent! / 100).clamp(0, 1),
                      minHeight: 4,
                      color: KomiColors.red,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${percent!.round()}% lido · pág. $page de ${comic.pageCount}',
                    style: text.bodyMedium,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.push(Routes.reader(comic.id)),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(started ? 'Continuar' : 'Ler'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push(Routes.comic(comic.id)),
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Detalhes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fileira "Top 10" com o número grande ao lado da capa, como nas referências.
class _TopRow extends StatelessWidget {
  const _TopRow({required this.comics});
  final List<Comic> comics;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.tertiary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader('Top 10 mais lidos do mês'),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: comics.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => InkWell(
              onTap: () => context.push(Routes.comic(comics[i].id)),
              child: Row(
                children: [
                  Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 96,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      color: primary,
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    child: ComicCover(comic: comics[i], showBadges: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
