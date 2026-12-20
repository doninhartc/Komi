import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../data/web/search_discovery.dart';
import '../../../data/web/source_suggestions.dart';
import '../../../domain/web/web_models.dart';
import 'web_providers.dart';

/// Adicionar ou editar uma fonte. Para adicionar basta o link do site: o app
/// preenche o nome pelo domínio e descobre sozinho o endereço de busca.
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
  late final _link = TextEditingController(text: widget.source?.baseUrl);
  late final _name = TextEditingController(text: widget.source?.name);
  late final _search = TextEditingController(
    text: widget.source?.searchUrlTemplate,
  );
  late WebLanguage _lang = widget.source?.language ?? WebLanguage.ptBr;
  late bool _fav = widget.source?.favorite ?? false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    FocusManager.instance.primaryFocus?.unfocus();
    _link.dispose();
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final Uri base;
    try {
      base = normalizeSiteUrl(_link.text);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    var name = _name.text.trim();
    var template = _search.text.trim();
    var confirmed = widget.source?.confirmed ?? true;
    var mensagem = '';
    if (template.isEmpty) {
      setState(() {
        _busy = true;
        _error = null;
      });
      final r = await widget.ref.read(searchDiscoveryProvider).discover(base);
      template = r.template;
      confirmed = r.confirmed;
      if (name.isEmpty) name = r.name;
      mensagem = r.confirmed
          ? 'Fonte "$name" adicionada. Achei a busca do site sozinho.'
          : 'Fonte "$name" adicionada, mas não consegui confirmar a busca do site (usei o padrão ?s=). '
                'Se não funcionar, toque em Editar e cole o endereço de busca.';
    } else {
      final erro = validateSource(
        name: name.isEmpty ? nameFromHost(base.host) : name,
        baseUrl: base.toString(),
        template: template,
      );
      if (erro != null) {
        setState(() => _error = erro);
        return;
      }
      confirmed = true;
      mensagem =
          'Fonte "${name.isEmpty ? nameFromHost(base.host) : name}" salva.';
    }
    if (name.isEmpty) name = nameFromHost(base.host);
    await widget.ref
        .read(webRepositoryProvider)
        .saveSource(
          WebSource(
            id:
                widget.source?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
            baseUrl: base.toString(),
            searchUrlTemplate: template,
            language: _lang,
            favorite: _fav,
            confirmed: confirmed,
          ),
        );
    widget.ref.invalidate(webSourcesProvider);
    // Tira o foco antes de fechar a folha: o teclado fecha junto.
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) Navigator.pop(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(mensagem), duration: const Duration(seconds: 7)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.source != null;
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
              editando ? 'Editar fonte' : 'Adicionar fonte',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              editando ? 'Ajuste os dados da fonte.' : 'Cole só o link do site. O Komi acha o nome e a busca sozinho.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _link,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              autofocus: !editando,
              decoration: const InputDecoration(
                labelText: 'Link do site',
                hintText: 'exemplo.com',
              ),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              initiallyExpanded: editando,
              title: const Text('Mais opções'),
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nome (opcional)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _search,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Endereço de busca (opcional)',
                    hintText: 'https://exemplo.com/?s={query}',
                    helperText: 'Deixe em branco para o Komi descobrir. Use {query} onde vai o título.',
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
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Expanded(child: Text('Procurando a busca do site…')),
                  ],
                ),
              ),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pergunta "Quer adicionar?" para uma sugestão do catálogo. Antes de salvar,
/// confere se o site responde.
Future<void> confirmAddSuggestion(
  BuildContext context,
  WidgetRef ref,
  SourceSuggestion s,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final quer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Adicionar ${s.name}?'),
      content: Text(
        '${s.about}\n\nIdioma: ${s.language.label}\n${Uri.parse(s.baseUrl).host}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Agora não'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Adicionar'),
        ),
      ],
    ),
  );
  if (quer != true || !context.mounted) return;

  var responde = true;
  try {
    final r = await ref
        .read(plainHttpProvider)
        .get(Uri.parse(s.baseUrl))
        .timeout(const Duration(seconds: 6));
    responde = r.statusCode < 400;
  } catch (_) {
    responde = false;
  }
  if (!responde && context.mounted) {
    final mesmoAssim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${s.name} não respondeu agora'),
        content: const Text(
          'Pode ser a internet ou o site fora do ar. Adicionar mesmo assim?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
    if (mesmoAssim != true) return;
  }
  await ref.read(webRepositoryProvider).saveSource(s.toSource());
  ref.invalidate(webSourcesProvider);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text('${s.name} adicionada às suas fontes.')),
    );
}

/// Sugestões de sites oficiais e legais que ainda não estão nas fontes.
Future<void> showSuggestionsSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => Consumer(
      builder: (context, ref, _) {
        final saved = ref.watch(webSourcesProvider).value ?? const [];
        final pend = pendingSuggestions(saved);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              'Descobrir fontes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text(
              'Sites oficiais e legais. O Komi pergunta antes de adicionar. Para outro site, use "Adicionar" e cole o link.',
            ),
            const SizedBox(height: 8),
            if (pend.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Você já adicionou todas as sugestões.'),
              ),
            for (final s in pend)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${s.name} · ${s.language.label}'),
                subtitle: Text(s.about),
                trailing: TextButton(
                  onPressed: () => confirmAddSuggestion(context, ref, s),
                  child: const Text('Adicionar'),
                ),
              ),
          ],
        );
      },
    ),
  );
}
