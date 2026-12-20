import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../data/web/link_preview.dart';
import '../../../data/web/search_discovery.dart';
import '../../online/ui/web_browser_screen.dart';

/// Adicionar → "Atalho de um site": cola o link, o Komi lê título, sinopse e
/// capa (como uma prévia de link) e guarda só isso na biblioteca. A leitura
/// continua abrindo o site na WebView integrada.
Future<void> showAddWebShortcut(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _Sheet(ref: ref),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.ref});
  final WidgetRef ref;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _link = TextEditingController();
  final _title = TextEditingController();
  Uri? _url;
  LinkPreview? _preview;
  bool _busy = false;
  bool _failed = false;
  String? _error;

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    _link.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _look() async {
    final Uri u;
    try {
      // Aceita o link completo: só garante o https.
      final t = _link.text.trim().replaceFirst(
        RegExp('^http://', caseSensitive: false),
        'https://',
      );
      u = Uri.parse(t.startsWith('https://') ? t : 'https://$t');
      if (!u.host.contains('.')) throw const FormatException();
    } on FormatException {
      setState(
        () => _error =
            'Esse endereço não parece um link. Exemplo: exemplo.com/obra',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _failed = false;
      _preview = null;
    });
    final pv = await widget.ref.read(linkPreviewProvider).fetch(u);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _url = u;
      _preview = pv;
      _failed = pv == null;
      if (pv != null) _title.text = pv.title ?? u.host;
    });
  }

  Future<void> _save() async {
    final u = _url!;
    final pv = _preview!;
    final messenger = ScaffoldMessenger.of(context);
    final dir = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'web_covers'),
    );
    final cover = pv.imageUrl == null
        ? null
        : await widget.ref
              .read(linkPreviewProvider)
              .saveCover(pv.imageUrl!, dir);
    final r = await widget.ref
        .read(webShortcutsProvider)
        .save(
          url: u,
          title: _title.text,
          description: pv.description,
          coverPath: cover,
        );
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          r.created
              ? 'Atalho salvo na biblioteca.'
              : 'Esse atalho já estava na biblioteca.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pv = _preview;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Atalho de um site', style: text.titleLarge),
            const SizedBox(height: 4),
            const Text(
              'Cole o link da obra. O Komi guarda só o título, a sinopse e a capa (como a prévia de um link); '
              'a leitura abre o próprio site, dentro do app, e lembra onde você parou.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _link,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              autofocus: true,
              onSubmitted: (_) => _look(),
              decoration: InputDecoration(
                labelText: 'Link da obra',
                hintText: 'exemplo.com/obra',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _busy ? null : _look,
              child: Text(_busy ? 'Lendo a página…' : 'Ver prévia'),
            ),
            if (pv != null) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 90,
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: pv.imageUrl == null
                            ? const ColoredBox(
                                color: Colors.black26,
                                child: Icon(Icons.public),
                              )
                            : Image.network(
                                pv.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.broken_image_outlined),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _title,
                          decoration: const InputDecoration(
                            labelText: 'Título',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pv.description ?? 'Sem sinopse',
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _save,
                child: const Text('Salvar na biblioteca'),
              ),
            ],
            if (_failed) ...[
              const SizedBox(height: 12),
              const Text(
                'Não consegui ler a prévia (o site pode recusar leitura automática). '
                'Abra o site aqui no app e toque em "Salvar na biblioteca" na página que você está vendo.',
              ),
              TextButton(
                onPressed: () {
                  final u = _url!;
                  Navigator.pop(context);
                  GoRouter.of(context).push(
                    Routes.web,
                    extra: WebOpenArgs(
                      u.toString(),
                      title: nameFromHost(u.host),
                    ),
                  );
                },
                child: const Text('Abrir o site no app'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
