import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_message.dart';
import '../../../data/online/mangadex_client.dart';
import '../../../data/providers.dart';
import '../../../shared/icons/komi_icon.dart';

class OnlineReadArgs {
  const OnlineReadArgs(this.manga, this.chapters, this.index);
  final OnlineManga manga;
  final List<OnlineChapter> chapters;
  final int index;
}

/// Leitor de capítulo online. Carrega a página atual e pré-carrega só as
/// próximas (3); descarta as já distantes, sem guardar nada em disco.
class OnlineReaderScreen extends ConsumerStatefulWidget {
  const OnlineReaderScreen({super.key, required this.args});
  final OnlineReadArgs args;

  @override
  ConsumerState<OnlineReaderScreen> createState() => _OnlineReaderScreenState();
}

class _OnlineReaderScreenState extends ConsumerState<OnlineReaderScreen> {
  static const _ahead = 3;
  late int _chapterIndex = widget.args.index;
  final _page = PageController();
  AtHomeChapter? _home;
  Object? _error;
  int _current = 0;
  bool _rtl = false;
  bool _bars = true;
  final _cache = <int, Future<Uint8List>>{};

  OnlineChapter get _chapter => widget.args.chapters[_chapterIndex];
  String get _progressKey => 'online.progress.${_chapter.id}';

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    setState(() {
      _home = null;
      _error = null;
      _cache.clear();
    });
    try {
      final prefs = ref.read(preferencesRepositoryProvider);
      final home = await ref.read(mangaDexClientProvider).atHome(_chapter.id);
      final saved = int.tryParse(await prefs.get(_progressKey) ?? '') ?? 0;
      _rtl = (await prefs.get('online.rtl')) == '1';
      if (!mounted) return;
      setState(() {
        _home = home;
        _current = saved.clamp(0, home.files.length - 1);
      });
      if (_page.hasClients) _page.jumpToPage(_current);
      _prefetch();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<Uint8List> _bytes(int i) => _cache.putIfAbsent(i, () async {
    final urls = _home!.urls;
    try {
      return Uint8List.fromList(
        await ref.read(mangaDexClientProvider).fetchImage(urls[i]),
      );
    } catch (e) {
      // Endereço expirado: pede um novo e tenta uma vez.
      final novo = await ref.read(mangaDexClientProvider).atHome(_chapter.id);
      _home = novo;
      return Uint8List.fromList(
        await ref.read(mangaDexClientProvider).fetchImage(novo.urls[i]),
      );
    }
  });

  void _prefetch() {
    if (_home == null) return;
    final n = _home!.files.length;
    for (var i = _current; i <= _current + _ahead && i < n; i++) {
      _bytes(i).ignore();
    }
    // Libera as distantes (mantém 2 para trás e as próximas).
    _cache.removeWhere((i, _) => i < _current - 2 || i > _current + _ahead + 1);
  }

  void _go(int delta) {
    final n = _home?.files.length ?? 0;
    final next = _current + delta;
    if (next < 0 || next >= n) return;
    _page.animateToPage(
      next,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
    );
  }

  Future<void> _changed(int i) async {
    setState(() => _current = i);
    _prefetch();
    await ref.read(preferencesRepositoryProvider).set(_progressKey, '$i');
  }

  void _otherChapter(int delta) {
    final next = _chapterIndex + delta;
    if (next < 0 || next >= widget.args.chapters.length) return;
    _chapterIndex = next;
    _open();
  }

  @override
  Widget build(BuildContext context) {
    final n = _home?.files.length ?? 0;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(userMessage(_error!), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _open,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            )
          else if (_home == null)
            const Center(child: CircularProgressIndicator())
          else
            PageView.builder(
              controller: _page,
              reverse: _rtl,
              itemCount: n + 1, // +1: tela de fim de capítulo
              onPageChanged: _changed,
              itemBuilder: (context, i) {
                if (i == n)
                  return _EndOfChapter(
                    hasNext: _chapterIndex + 1 < widget.args.chapters.length,
                    onNext: () => _otherChapter(1),
                  );
                return GestureDetector(
                  onTapUp: (d) {
                    final x =
                        d.globalPosition.dx / MediaQuery.sizeOf(context).width;
                    if (x < 0.3) {
                      _go(_rtl ? 1 : -1);
                    } else if (x > 0.7) {
                      _go(_rtl ? -1 : 1);
                    } else {
                      setState(() => _bars = !_bars);
                    }
                  },
                  child: InteractiveViewer(
                    maxScale: 5,
                    child: Center(
                      child: FutureBuilder<Uint8List>(
                        future: _bytes(i),
                        builder: (context, snap) {
                          if (snap.hasError) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(userMessage(snap.error!)),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _cache.remove(i)),
                                  child: const Text('Tentar de novo'),
                                ),
                              ],
                            );
                          }
                          if (!snap.hasData)
                            return const CircularProgressIndicator();
                          return Image.memory(
                            snap.data!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            gaplessPlayback: true,
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          if (_bars)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Material(
                color: Colors.black87,
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Voltar',
                        icon: const KomiIcon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Text(
                          '${widget.args.manga.title} · ${_chapter.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (n > 0) Text('${(_current + 1).clamp(1, n)} / $n'),
                      IconButton(
                        tooltip: _rtl
                            ? 'Ler da esquerda'
                            : 'Ler da direita (mangá)',
                        icon: KomiIcon(_rtl ? Icons.west : Icons.east),
                        onPressed: () async {
                          setState(() => _rtl = !_rtl);
                          await ref
                              .read(preferencesRepositoryProvider)
                              .set('online.rtl', _rtl ? '1' : '0');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 8,
            left: 12,
            child: Text(
              'Fonte: MangaDex',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndOfChapter extends StatelessWidget {
  const _EndOfChapter({required this.hasNext, required this.onNext});
  final bool hasNext;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const KomiIcon(Icons.check_circle_outline, size: 48),
        const SizedBox(height: 12),
        const Text('Fim do capítulo'),
        const SizedBox(height: 16),
        if (hasNext)
          FilledButton(
            onPressed: onNext,
            child: const Text('Próximo capítulo'),
          ),
      ],
    ),
  );
}
