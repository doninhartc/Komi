import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/web/web_models.dart';
import 'web_providers.dart';

/// Adicionar ou editar uma fonte (o app não traz nenhuma).
Future<void> showSourceEditor(
  BuildContext context,
  WidgetRef ref, {
  WebSource? source,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _Editor(source: source, ref: ref),
  );
}

class _Editor extends StatefulWidget {
  const _Editor({required this.source, required this.ref});
  final WebSource? source;
  final WidgetRef ref;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final _name = TextEditingController(text: widget.source?.name);
  late final _base = TextEditingController(
    text: widget.source?.baseUrl ?? 'https://',
  );
  late final _search = TextEditingController(
    text: widget.source?.searchUrlTemplate ?? 'https://',
  );
  late WebLanguage _lang = widget.source?.language ?? WebLanguage.ptBr;
  late bool _fav = widget.source?.favorite ?? false;
  String? _error;

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    _name.dispose();
    _base.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final erro = validateSource(
      name: _name.text,
      baseUrl: _base.text,
      template: _search.text,
    );
    if (erro != null) {
      setState(() => _error = erro);
      return;
    }
    await widget.ref
        .read(webRepositoryProvider)
        .saveSource(
          WebSource(
            id:
                widget.source?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            name: _name.text.trim(),
            baseUrl: _base.text.trim(),
            searchUrlTemplate: _search.text.trim(),
            language: _lang,
            favorite: _fav,
          ),
        );
    widget.ref.invalidate(webSourcesProvider);
    // Tira o foco antes de fechar a folha: assim o teclado fecha junto e a
    // tela de trás volta ao tamanho normal.
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
            Text(
              widget.source == null ? 'Adicionar fonte' : 'Editar fonte',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text(
              'Você escolhe os sites. O Komi só abre a busca deles dentro do app.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _base,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Endereço do site',
                hintText: 'https://exemplo.com',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _search,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Endereço de busca',
                hintText: 'https://exemplo.com/?s={query}',
                helperText: 'Use {query} onde vai o título buscado',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<WebLanguage>(
              segments: [
                for (final l in WebLanguage.values)
                  ButtonSegment(value: l, label: Text(l.label)),
              ],
              selected: {_lang},
              onSelectionChanged: (v) => setState(() => _lang = v.single),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Favorita'),
              value: _fav,
              onChanged: (v) => setState(() => _fav = v),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(onPressed: _save, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
