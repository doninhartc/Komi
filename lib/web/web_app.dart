import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/theme/app_theme.dart';

import 'package:idb_shim/idb_browser.dart';

import 'web_comic.dart';
import 'web_library_store.dart';

/// Komi no navegador: abre CBZ do próprio computador, sem enviar nada a servidor.
class KomiWebApp extends StatelessWidget {
  const KomiWebApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Komi',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.dark,
    home: const WebHome(),
  );
}

class WebHome extends StatefulWidget {
  const WebHome({super.key});
  @override
  State<WebHome> createState() => _WebHomeState();
}

class _WebHomeState extends State<WebHome> {
  final _comics = <WebComic>[];
  String? _error;
  bool _busy = false;
  late final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  WebLibraryStore? _store;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  /// Reabre a estante salva no navegador. Falha de armazenamento nunca
  /// derruba o site: ele só deixa de lembrar os arquivos.
  Future<void> _restore() async {
    try {
      _store = await WebLibraryStore.open(idbFactoryBrowser);
      for (final e in (await _store!.all()).entries) {
        try {
          _comics.add(WebComic.fromBytes(e.key, e.value));
        } on FormatException {
          await _store!.delete(e.key);
        }
      }
    } catch (_) {
      _store = null;
    }
    if (mounted) setState(() {});
  }

  Future<void> _remove(WebComic c) async {
    setState(() => _comics.remove(c));
    try {
      await _store?.delete(c.name);
    } catch (_) {}
  }

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['cbz', 'zip'],
      );
      for (final f in files) {
        final bytes = await f.readAsBytes();
        try {
          final c = WebComic.fromBytes(f.name, bytes);
          _comics.removeWhere((x) => x.key == c.key);
          _comics.add(c);
          try {
            await _store?.put(f.name, bytes);
          } catch (_) {
            _error =
                '${f.name}: sem espaço para guardar; fica só nesta visita.';
          }
        } on FormatException catch (e) {
          _error = '${f.name}: ${e.message}';
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KOMI',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: _busy ? null : _pick,
              icon: const Icon(Icons.folder_open),
              label: const Text('Abrir CBZ'),
            ),
          ),
        ],
      ),
      body: _comics.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_stories_outlined, size: 72),
                    const SizedBox(height: 16),
                    Text('Abra seus quadrinhos', style: text.headlineSmall),
                    const SizedBox(height: 8),
                    const Text(
                      'Escolha arquivos CBZ do seu computador. Eles são lidos '
                      'aqui no navegador e não são enviados a lugar nenhum.',
                      textAlign: TextAlign.center,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Guardado neste navegador · segure uma capa para remover',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          childAspectRatio: 0.58,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                    itemCount: _comics.length,
                    itemBuilder: (context, i) {
                      final c = _comics[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onLongPress: () => _remove(c),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WebReader(comic: c, prefs: _prefs),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox.expand(
                                  child: Image.memory(
                                    c.page(0),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.title,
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
                ),
              ],
            ),
    );
  }
}

/// Leitor: setas do teclado, toque nas laterais, zoom com roda/pinça e
/// progresso lembrado por obra. Direção (esq→dir ou dir→esq) é uma chave.
class WebReader extends StatefulWidget {
  const WebReader({super.key, required this.comic, required this.prefs});
  final WebComic comic;
  final Future<SharedPreferences> prefs;

  @override
  State<WebReader> createState() => _WebReaderState();
}

class _WebReaderState extends State<WebReader> {
  late final PageController _page = PageController();
  final _focus = FocusNode();
  int _index = 0;
  bool _rtl = false;
  bool _bars = true;

  String get _key => 'progress:${widget.comic.key}';

  @override
  void initState() {
    super.initState();
    widget.prefs.then((p) {
      final saved = (p.getInt(_key) ?? 0).clamp(0, widget.comic.pageCount - 1);
      if (!mounted) return;
      setState(() {
        _rtl = p.getBool('rtl') ?? false;
        _index = saved;
      });
      if (_page.hasClients) _page.jumpToPage(saved);
    });
  }

  @override
  void dispose() {
    _page.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final next = (_index + delta).clamp(0, widget.comic.pageCount - 1);
    _page.animateToPage(
      next,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  Future<void> _changed(int i) async {
    setState(() => _index = i);
    (await widget.prefs).setInt(_key, i);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.comic.pageCount;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: (_, e) {
          if (e is! KeyDownEvent) return KeyEventResult.ignored;
          final k = e.logicalKey;
          if (k == LogicalKeyboardKey.arrowRight) _go(_rtl ? -1 : 1);
          if (k == LogicalKeyboardKey.arrowLeft) _go(_rtl ? 1 : -1);
          if (k == LogicalKeyboardKey.escape) Navigator.of(context).maybePop();
          return KeyEventResult.handled;
        },
        child: Stack(
          children: [
            PageView.builder(
              controller: _page,
              reverse: _rtl,
              itemCount: n,
              onPageChanged: _changed,
              itemBuilder: (_, i) => GestureDetector(
                onTapUp: (d) {
                  final w = MediaQuery.sizeOf(context).width;
                  final x = d.globalPosition.dx / w;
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
                    child: Image.memory(
                      widget.comic.page(i),
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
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
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Text(
                            widget.comic.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('${_index + 1} / $n'),
                        IconButton(
                          tooltip: _rtl
                              ? 'Ler da esquerda'
                              : 'Ler da direita (mangá)',
                          icon: Icon(_rtl ? Icons.west : Icons.east),
                          onPressed: () async {
                            setState(() => _rtl = !_rtl);
                            (await widget.prefs).setBool('rtl', _rtl);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
