import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/router.dart';
import '../../../core/errors/user_message.dart';
import '../../../data/online/chapter_download.dart';
import '../../../data/online/mangadex_client.dart';
import '../../../domain/usecases/comic_file_rules.dart';
import '../../../domain/usecases/comic_importer.dart';
import '../../../domain/usecases/scan_planner.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/error_view.dart';
import '../../organize/application/auto_organize.dart';
import 'online_widgets.dart';
import 'online_reader_screen.dart';
import '../../../shared/icons/komi_icon.dart';

/// Detalhes de uma obra online: sinopse, idioma e lista de capítulos.
class OnlineMangaScreen extends ConsumerStatefulWidget {
  const OnlineMangaScreen({super.key, required this.manga});
  final OnlineManga manga;

  @override
  ConsumerState<OnlineMangaScreen> createState() => _OnlineMangaScreenState();
}

class _OnlineMangaScreenState extends ConsumerState<OnlineMangaScreen> {
  late String _lang = widget.manga.languages.contains('pt-br') ? 'pt-br' : 'en';
  final _chapters = <OnlineChapter>[];
  Object? _error;
  bool _loading = true;
  bool _more = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _chapters.clear();
      _more = true;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(mangaDexClientProvider)
          .chapters(widget.manga.id, langs: [_lang], offset: _chapters.length);
      _chapters.addAll(page);
      _more = page.length >= 50; // páginas de 100 com externos descartados
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  final _baixando = <String>{};

  /// Baixa o capítulo pela API oficial, monta o CBZ e cadastra na biblioteca.
  Future<void> _download(OnlineChapter c) async {
    if (!_baixando.add(c.id)) return;
    setState(() {});
    final messenger = ScaffoldMessenger.of(context);
    final cliente = ref.read(mangaDexClientProvider);
    final importer = ref.read(comicImporterProvider);
    try {
      final dir = Directory(
        p.join((await getApplicationSupportDirectory()).path, 'imported'),
      );
      final path = await downloadChapterAsCbz(
        cliente,
        manga: widget.manga,
        chapter: c,
        destDir: dir,
      );
      final r = await importer.import(
        ScanCandidate(type: archiveTypeOf(path)!, path: path),
      );
      if (r.outcome == ImportOutcome.existing) {
        File(path).deleteSync();
      } else {
        await autoOrganizeImported(ref);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            r.outcome == ImportOutcome.existing
                ? 'Esse capítulo já está na biblioteca.'
                : '${c.label} baixado. Está na sua biblioteca.',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessage(e))));
    }
    _baixando.remove(c.id);
    if (mounted) setState(() {});
  }

  void _read(int i) => context.push(
    Routes.onlineRead,
    extra: OnlineReadArgs(widget.manga, List.of(_chapters), i),
  );

  @override
  Widget build(BuildContext context) {
    final m = widget.manga;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 120, child: OnlineCover(manga: m, radius: 12)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.title,
                      style: text.titleLarge,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      [
                        if (m.year != null) '${m.year}',
                        if (m.status != null) _status(m.status!),
                      ].join(' · '),
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    MangaDexAttribution(url: m.pageUrl),
                  ],
                ),
              ),
            ],
          ),
          if (m.description != null) ...[
            const SizedBox(height: 12),
            Text(
              m.description!,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium,
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (code, label) in [
                ('pt-br', 'Português'),
                ('en', 'Inglês'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    label: Text(label),
                    selected: _lang == code,
                    onSelected: (_) {
                      if (_lang == code) return;
                      setState(() => _lang = code);
                      _load(reset: true);
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_error != null && _chapters.isEmpty)
            SizedBox(
              height: 200,
              child: ErrorView(
                error: _error!,
                onRetry: () => _load(reset: true),
              ),
            )
          else ...[
            for (final (i, c) in _chapters.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  c.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${c.pages} páginas${c.volume == null ? '' : ' · Vol. ${c.volume}'}',
                ),
                trailing: _baixando.contains(c.id)
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        tooltip: 'Baixar para a biblioteca',
                        icon: const KomiIcon(Icons.download),
                        onPressed: () => _download(c),
                      ),
                onTap: () => _read(i),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_chapters.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('Nenhum capítulo neste idioma. Tente o outro.'),
                ),
              )
            else if (_more)
              TextButton(
                onPressed: _load,
                child: const Text('Carregar mais capítulos'),
              ),
          ],
        ],
      ),
    );
  }

  String _status(String s) => switch (s) {
    'ongoing' => 'Em andamento',
    'completed' => 'Completo',
    'hiatus' => 'Em hiato',
    'cancelled' => 'Cancelado',
    _ => s,
  };
}
