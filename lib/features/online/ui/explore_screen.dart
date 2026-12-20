import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/online/mangadex_client.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import 'online_widgets.dart';
import '../../../data/online/showcase.dart';
import '../../../shared/icons/komi_icon.dart';
import 'web_browser_screen.dart';
import 'genre_screen.dart';
import 'mangadex_browse_screen.dart';
import 'web_providers.dart';
import 'web_source_editor.dart';
import 'showcase_detail.dart';
import '../../../domain/web/web_models.dart';

/// Explorar: catálogo online do MangaDex (API oficial, grátis). Só busca
/// quando a pessoa digita, para respeitar o limite de pedidos da API.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _text = TextEditingController();
  Timer? _debounce;
  AsyncValue<List<OnlineManga>>? _result;
  int _seq = 0;
  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String t) {
    _debounce?.cancel();
    if (t.trim().length < 2) {
      setState(() => _result = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), _search);
  }

  Future<void> _search() async {
    final q = _text.text.trim();
    if (q.length < 2) return;
    final mine = ++_seq;
    setState(() => _result = const AsyncLoading());
    final r = await AsyncValue.guard(
      () => ref.read(mangaDexClientProvider).search(q),
    );
    if (mounted && mine == _seq) setState(() => _result = r);
  }

  Widget _grid(
    BuildContext context,
    List<OnlineManga> value, {
    String? titulo,
  }) {
    final text = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        if (titulo != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            sliver: SliverToBoxAdapter(
              child: Text(
                titulo,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio:
                  0.52 /
                  (1 +
                      (MediaQuery.textScalerOf(context).scale(14) / 14 - 1)
                              .clamp(0.0, 1.5) *
                          0.35),
            ),
            itemCount: value.length,
            itemBuilder: (context, i) => InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => context.push(Routes.onlineManga, extra: value[i]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OnlineCover(manga: value[i]),
                  const SizedBox(height: 6),
                  Text(
                    value[i].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // O conteúdo não encolhe com o teclado (evita ficar "preso" pequeno se o
      // teclado fechar sem a tela perceber); cada folha cuida do próprio teclado.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text('Explorar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _text,
              onChanged: _onChanged,
              onSubmitted: (_) {
                _debounce?.cancel();
                _search();
              },
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar no catálogo...',
                prefixIcon: KomiIcon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: switch (_result) {
              null => const _Inicio(),
              AsyncLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              AsyncError(:final error) => ErrorView(
                error: error,
                onRetry: _search,
              ),
              AsyncData(:final value) when value.isEmpty => const EmptyState(
                icon: Icons.search_off,
                title: 'Nada encontrado',
                message: 'Tente outro nome ou outra grafia.',
              ),
              AsyncData(:final value) => _grid(context, value),
            },
          ),
          // Atribuição do catálogo só quando há resultados do MangaDex.
          if (_result != null)
            const Padding(
              padding: EdgeInsets.only(bottom: 100),
              child: MangaDexAttribution(),
            ),
        ],
      ),
    );
  }
}

/// Tela sem busca: continuar na Web, fontes salvas e vitrine "Em cartaz".
class _Inicio extends ConsumerWidget {
  const _Inicio();

  String _ago(DateTime d) {
    final m = DateTime.now().difference(d);
    if (m.inMinutes < 1) return 'agora';
    if (m.inHours < 1) return 'há ${m.inMinutes} min';
    if (m.inDays < 1) return 'há ${m.inHours} h';
    return 'há ${m.inDays} d';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final history = ref.watch(webHistoryProvider).value ?? const [];
    final sources = ref.watch(webSourcesProvider).value ?? const [];

    Widget titulo(String t, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (history.isNotEmpty) ...[
          titulo('Continuar na Web'),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: history.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final h = history[i];
                return SizedBox(
                  width: 220,
                  child: Card(
                    child: InkWell(
                      onTap: () => context.push(
                        Routes.web,
                        extra: WebOpenArgs(
                          h.currentUrl,
                          language: h.language,
                          title: h.title,
                        ),
                      ),
                      onLongPress: () async {
                        await ref
                            .read(webRepositoryProvider)
                            .removeHistory(h.currentUrl);
                        ref.invalidate(webHistoryProvider);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (h.saved)
                                  KomiIcon(
                                    Icons.star,
                                    size: 14,
                                    color: scheme.tertiary,
                                  ),
                                if (h.saved) const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    h.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              '${h.domain} · ${_ago(h.lastAccess)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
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
        titulo(
          'Fontes salvas',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => showSuggestionsSheet(context, ref),
                child: const Text('Descobrir'),
              ),
              TextButton.icon(
                onPressed: () => showSourceEditor(context, ref),
                icon: const KomiIcon(Icons.add),
                label: const Text('Adicionar'),
              ),
            ],
          ),
        ),
        if (sources.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Você ainda não adicionou fontes. Adicione o site que você usa para ler: '
              'depois é só tocar numa obra em cartaz e buscar nele.',
            ),
          )
        else
          for (final s in sortSourcesForSearch(sources))
            ListTile(
              leading: KomiIcon(
                s.favorite ? Icons.star : Icons.public,
                color: s.favorite ? scheme.tertiary : null,
              ),
              title: Text(s.name),
              subtitle: Text(
                '${s.language.label} · ${Uri.tryParse(s.baseUrl)?.host ?? s.baseUrl}',
              ),
              onTap: () => context.push(
                Routes.web,
                extra: WebOpenArgs(
                  s.baseUrl,
                  language: s.language,
                  title: s.name,
                ),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  final repo = ref.read(webRepositoryProvider);
                  if (v == 'edit') {
                    await showSourceEditor(context, ref, source: s);
                  } else if (v == 'fav') {
                    await repo.saveSource(s.copyWith(favorite: !s.favorite));
                    ref.invalidate(webSourcesProvider);
                  } else if (v == 'del') {
                    await repo.removeSource(s.id);
                    ref.invalidate(webSourcesProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('"${s.name}" removida'),
                            action: SnackBarAction(
                              label: 'Desfazer',
                              onPressed: () async {
                                await repo.saveSource(s);
                                ref.invalidate(webSourcesProvider);
                              },
                            ),
                          ),
                        );
                    }
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(
                    value: 'fav',
                    child: Text(
                      s.favorite ? 'Tirar dos favoritos' : 'Favoritar',
                    ),
                  ),
                  const PopupMenuItem(value: 'del', child: Text('Remover')),
                ],
              ),
            ),
        const _Fileira('Em cartaz', ShowcaseQuery(ShowcaseKind.emCartaz)),
        const _Fileira('Populares', ShowcaseQuery(ShowcaseKind.populares)),
        const _Fileira(
          'Mais bem avaliados',
          ShowcaseQuery(ShowcaseKind.melhores),
        ),
        const _Fileira('Lançamentos', ShowcaseQuery(ShowcaseKind.lancamentos)),
        titulo('Gêneros'),
        SizedBox(
          height: 64,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              for (final (label, genre) in genres)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    label: Text(label),
                    onPressed: () => context.push(
                      Routes.genre,
                      extra: (label: label, genre: genre),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Destaques das fontes com API oficial (hoje, o MangaDex): abrem direto
        // na obra, dentro do app. As demais fontes abrem o site na WebView.
        if (sources.any(
          (s) => siteOf(Uri.tryParse(s.baseUrl)?.host ?? '') == 'mangadex.org',
        )) ...[
          const _CategoriasMangaDex(),
          const _DestaquesMangaDex(),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Text(
            'Fileiras: dados do AniList. Busca no catálogo: MangaDex.',
          ),
        ),
      ],
    );
  }
}

/// Uma fileira horizontal da vitrine; só consulta quando aparece na tela.
class _Fileira extends ConsumerWidget {
  const _Fileira(this.titulo, this.query);
  final String titulo;
  final ShowcaseQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final dados = ref.watch(showcaseItemsProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
          child: Text(
            titulo,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        switch (dados) {
          AsyncLoading() => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          AsyncError(:final error) => SizedBox(
            height: 150,
            child: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(showcaseItemsProvider(query)),
            ),
          ),
          AsyncData(:final value) when value.isEmpty => const SizedBox(
            height: 60,
            child: Center(child: Text('Nada por aqui agora.')),
          ),
          AsyncData(:final value) => SizedBox(
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: value.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => showShowcaseDetail(context, value[i]),
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 2 / 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: value[i].coverUrl == null
                                ? const KomiIcon(Icons.menu_book_outlined)
                                : Image.network(
                                    value[i].coverUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const KomiIcon(
                                      Icons.broken_image_outlined,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        value[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        },
      ],
    );
  }
}

/// Destaques do MangaDex (fonte salva com API oficial): tocar abre a obra no app.
class _DestaquesMangaDex extends ConsumerWidget {
  const _DestaquesMangaDex();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final dados = ref.watch(mangaDexFeaturedProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
          child: Text(
            'Destaques do MangaDex',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        switch (dados) {
          AsyncLoading() => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          AsyncError(:final error) => SizedBox(
            height: 150,
            child: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(mangaDexFeaturedProvider),
            ),
          ),
          AsyncData(:final value) => SizedBox(
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: value.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => context.push(Routes.onlineManga, extra: value[i]),
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OnlineCover(manga: value[i]),
                      const SizedBox(height: 6),
                      Text(
                        value[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        },
      ],
    );
  }
}

/// Categorias e filtros que o próprio MangaDex oferece (API oficial): gêneros e
/// temas, situação e público. Tocar lista as obras dentro do app.
class _CategoriasMangaDex extends ConsumerWidget {
  const _CategoriasMangaDex();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final tags = ref.watch(mangaDexTagsProvider);
    void abrir(BrowseArgs a) => context.push(Routes.mangadexBrowse, extra: a);
    Widget chips(List<Widget> c) => SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        children: [
          for (final w in c)
            Padding(padding: const EdgeInsets.only(right: 8), child: w),
        ],
      ),
    );
    ActionChip chip(String label, VoidCallback f) => ActionChip(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      label: Text(label),
      onPressed: f,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Text(
            'Categorias do MangaDex',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        chips([
          for (final (l, v) in mangaDexStatuses)
            chip(l, () => abrir(BrowseArgs(l, status: v))),
          for (final (l, v) in mangaDexDemographics)
            chip(l, () => abrir(BrowseArgs(l, demographic: v))),
        ]),
        switch (tags) {
          AsyncData(:final value) => chips([
            for (final t in value)
              chip(
                tagLabel(t),
                () => abrir(BrowseArgs(tagLabel(t), tagId: t.id)),
              ),
          ]),
          AsyncError() => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton(
              onPressed: () => ref.invalidate(mangaDexTagsProvider),
              child: const Text('Carregar categorias de novo'),
            ),
          ),
          _ => const SizedBox(
            height: 64,
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}
