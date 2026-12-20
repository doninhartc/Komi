import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/online/mangadex_client.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import 'online_widgets.dart';

/// Nomes em português das categorias mais comuns (a API só traz inglês).
const _tagPt = {
  'Action': 'Ação',
  'Adventure': 'Aventura',
  'Comedy': 'Comédia',
  'Drama': 'Drama',
  'Fantasy': 'Fantasia',
  'Horror': 'Terror',
  'Mystery': 'Mistério',
  'Psychological': 'Psicológico',
  'Romance': 'Romance',
  'Sci-Fi': 'Ficção científica',
  'Slice of Life': 'Cotidiano',
  'Sports': 'Esportes',
  'Supernatural': 'Sobrenatural',
  'Historical': 'Histórico',
  'Tragedy': 'Tragédia',
  'Thriller': 'Suspense',
  'Crime': 'Crime',
  'Superhero': 'Super-herói',
  'Magic': 'Magia',
  'School Life': 'Vida escolar',
  'Martial Arts': 'Artes marciais',
  'Medical': 'Médico',
  'Mecha': 'Mecha',
  'Isekai': 'Isekai',
  'Philosophical': 'Filosófico',
  'Wuxia': 'Wuxia',
};

String tagLabel(MangaTag t) => _tagPt[t.name] ?? t.name;

const mangaDexStatuses = <(String, String)>[
  ('Em andamento', 'ongoing'),
  ('Completas', 'completed'),
];
const mangaDexDemographics = <(String, String)>[
  ('Shounen', 'shounen'),
  ('Seinen', 'seinen'),
  ('Shoujo', 'shoujo'),
  ('Josei', 'josei'),
];

/// Categorias da API do MangaDex (carregadas uma vez).
final mangaDexTagsProvider = FutureProvider<List<MangaTag>>((ref) async {
  final t = await ref.watch(mangaDexClientProvider).tags();
  return [
    for (final x in t)
      if (x.group == 'genre' || x.group == 'theme') x,
  ]..sort((a, b) => tagLabel(a).compareTo(tagLabel(b)));
});

class BrowseArgs {
  const BrowseArgs(this.label, {this.tagId, this.status, this.demographic});
  final String label;
  final String? tagId;
  final String? status;
  final String? demographic;
}

/// Obras de uma categoria/filtro do MangaDex; abre a obra dentro do app.
class MangaDexBrowseScreen extends ConsumerStatefulWidget {
  const MangaDexBrowseScreen({super.key, required this.args});
  final BrowseArgs args;

  @override
  ConsumerState<MangaDexBrowseScreen> createState() =>
      _MangaDexBrowseScreenState();
}

class _MangaDexBrowseScreenState extends ConsumerState<MangaDexBrowseScreen> {
  final _items = <OnlineManga>[];
  Object? _error;
  bool _loading = true;
  bool _more = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final a = widget.args;
      final page = await ref
          .read(mangaDexClientProvider)
          .search(
            '',
            offset: _items.length,
            tagIds: [if (a.tagId != null) a.tagId!],
            status: a.status,
            demographic: a.demographic,
          );
      _items.addAll(page);
      _more = page.length >= 20;
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.args.label)),
      body: _error != null && _items.isEmpty
          ? ErrorView(error: _error!, onRetry: _load)
          : _items.isEmpty && !_loading
          ? const EmptyState(
              icon: Icons.search_off,
              title: 'Nada por aqui',
              message: 'Não achei obras com esse filtro.',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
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
              itemCount: _items.length + (_loading || _more ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _items.length) {
                  return Center(
                    child: _loading
                        ? const CircularProgressIndicator()
                        : TextButton(
                            onPressed: _load,
                            child: const Text('Mais'),
                          ),
                  );
                }
                final m = _items[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.push(Routes.onlineManga, extra: m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OnlineCover(manga: m),
                      const SizedBox(height: 6),
                      Text(
                        m.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
