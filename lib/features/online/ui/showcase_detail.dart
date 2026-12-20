import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/online/mangadex_client.dart';
import '../../../data/online/showcase.dart';
import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';
import 'web_browser_screen.dart';
import 'web_providers.dart';
import 'web_source_editor.dart';
import '../../../data/web/source_suggestions.dart';
import '../../../shared/icons/komi_icon.dart';

/// Detalhes de uma obra da vitrine, com "Buscar nas suas fontes".
Future<void> showShowcaseDetail(BuildContext context, ShowcaseItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => _Detail(item: item, scroll: scroll),
    ),
  );
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.item, required this.scroll});
  final ShowcaseItem item;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final fontes = sortSourcesForSearch(
      ref.watch(webSourcesProvider).value ?? const [],
    );
    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: item.coverUrl == null
                      ? const ColoredBox(
                          color: Colors.black26,
                          child: KomiIcon(Icons.menu_book_outlined),
                        )
                      : Image.network(
                          item.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const KomiIcon(Icons.broken_image_outlined),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: text.titleLarge),
                  if (item.altTitle != null && item.altTitle != item.title)
                    Text(item.altTitle!, style: text.bodySmall),
                  const SizedBox(height: 8),
                  Text('Dados: ${item.provider}', style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
        if (item.synopsis != null) ...[
          const SizedBox(height: 16),
          Text(item.synopsis!, style: text.bodyMedium),
        ],
        const SizedBox(height: 24),
        Text('Buscar nas suas fontes', style: text.titleMedium),
        const SizedBox(height: 4),
        if (fontes.isEmpty) ...[
          const Text(
            'Você ainda não adicionou nenhuma fonte. Adicione o site que você usa para ler e a busca abre aqui dentro.',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showSourceEditor(context, ref),
            icon: const KomiIcon(Icons.add),
            label: const Text('Adicionar fonte'),
          ),
        ] else ...[
          for (final s in fontes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: KomiIcon(s.favorite ? Icons.star : Icons.public),
              title: Text(s.name),
              subtitle: Text(
                '${s.language.label} · ${Uri.tryParse(s.baseUrl)?.host ?? ''}'
                '${siteOf(Uri.tryParse(s.baseUrl)?.host ?? '') == 'mangadex.org' ? ' · leitura e download no app' : ' · sem download nesta fonte'}',
              ),
              trailing: const KomiIcon(Icons.open_in_new),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final nav = GoRouter.of(context);
                if (siteOf(Uri.tryParse(s.baseUrl)?.host ?? '') ==
                    'mangadex.org') {
                  // MangaDex: abre a obra direto, pela API oficial.
                  final achou = await _abrirNoMangaDex(ref, item.title);
                  if (achou != null) {
                    if (context.mounted) Navigator.pop(context);
                    nav.push(Routes.onlineManga, extra: achou);
                    return;
                  }
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Não achei essa obra no MangaDex.'),
                    ),
                  );
                  return;
                }
                if (!context.mounted) return;
                Navigator.pop(context);
                context.push(
                  Routes.web,
                  extra: WebOpenArgs(
                    s.searchUri(item.title).toString(),
                    language: s.language,
                    title: s.name,
                  ),
                );
                if (!s.confirmed) {
                  // A busca deste site é um palpite: deixa o título pronto para colar.
                  Clipboard.setData(ClipboardData(text: item.title));
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Se a busca não achar nada, cole o título (copiado) na busca do site.',
                      ),
                    ),
                  );
                }
              },
            ),
        ],
        // Poucas fontes: sugere sites oficiais e pergunta antes de adicionar.
        if (fontes.length < 2) ...[
          const SizedBox(height: 16),
          Text('Quer mais fontes?', style: text.titleMedium),
          for (final sug in pendingSuggestions(fontes).take(3))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${sug.name} · ${sug.language.label}'),
              subtitle: Text(
                sug.about,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: TextButton(
                onPressed: () => confirmAddSuggestion(context, ref, sug),
                child: const Text('Adicionar'),
              ),
            ),
          TextButton(
            onPressed: () => showSuggestionsSheet(context, ref),
            child: const Text('Ver todas as sugestões'),
          ),
        ],
      ],
    );
  }
}

/// Procura a obra no MangaDex pelo título e devolve a melhor correspondência.
Future<OnlineManga?> _abrirNoMangaDex(WidgetRef ref, String title) async {
  try {
    final r = await ref.read(mangaDexClientProvider).search(title, limit: 5);
    if (r.isEmpty) return null;
    String n(String s) => s.toLowerCase().replaceAll(RegExp(r'\W+'), '');
    return r.firstWhere((m) => n(m.title) == n(title), orElse: () => r.first);
  } catch (_) {
    return null;
  }
}
