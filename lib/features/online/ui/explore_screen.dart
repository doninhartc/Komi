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
  AsyncValue<List<OnlineManga>> _cartaz = const AsyncLoading();

  @override
  void initState() {
    super.initState();
    _loadCartaz();
  }

  Future<void> _loadCartaz() async {
    setState(() => _cartaz = const AsyncLoading());
    final r = await AsyncValue.guard(
      () => ref.read(mangaDexClientProvider).nowPublishing(),
    );
    if (mounted) setState(() => _cartaz = r);
  }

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
                hintText: 'Buscar obras online...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: switch (_result) {
              // Sem busca: mostra o que está "em cartaz" (obras em publicação
              // com capítulo novo), uma única consulta ao abrir.
              null => switch (_cartaz) {
                AsyncLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                AsyncError(:final error) => ErrorView(
                  error: error,
                  onRetry: _loadCartaz,
                ),
                AsyncData(:final value) when value.isEmpty => const EmptyState(
                  icon: Icons.travel_explore,
                  title: 'Catálogo online',
                  message: 'Busque mangás, manhwas e quadrinhos em português e inglês.',
                ),
                AsyncData(:final value) => _grid(
                  context,
                  value,
                  titulo: 'Em cartaz',
                ),
              },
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
          const Padding(
            padding: EdgeInsets.only(bottom: 100),
            child: MangaDexAttribution(),
          ),
        ],
      ),
    );
  }
}
