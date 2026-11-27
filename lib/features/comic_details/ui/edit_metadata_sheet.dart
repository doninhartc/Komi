import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../library/application/library_providers.dart';

Future<void> showEditMetadataSheet(BuildContext context, Comic comic) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditMetadataSheet(comic: comic),
    );

/// Edição das informações internas (RF-004). Altera só o banco do Komi —
/// nunca o arquivo original nem o ComicInfo.xml.
class _EditMetadataSheet extends ConsumerStatefulWidget {
  const _EditMetadataSheet({required this.comic});
  final Comic comic;

  @override
  ConsumerState<_EditMetadataSheet> createState() => _EditMetadataSheetState();
}

class _EditMetadataSheetState extends ConsumerState<_EditMetadataSheet> {
  final _form = GlobalKey<FormState>();
  final _seriesFocus = FocusNode();
  late final _title = TextEditingController(text: widget.comic.title);
  late final _original = TextEditingController(
    text: widget.comic.originalTitle,
  );
  late final _author = TextEditingController(text: widget.comic.author);
  late final _artist = TextEditingController(text: widget.comic.artist);
  late final _publisher = TextEditingController(text: widget.comic.publisher);
  late final _genre = TextEditingController(text: widget.comic.genre);
  late final _seriesName = TextEditingController(
    text: ref.read(seriesNamesProvider).value?[widget.comic.seriesId] ?? '',
  );
  late final _seriesNumber = TextEditingController(
    text: _formatNumber(widget.comic.seriesNumber),
  );

  static String _formatNumber(double? n) =>
      n == null ? '' : n.toString().replaceAll(RegExp(r'\.0$'), '');
  late final _description = TextEditingController(
    text: widget.comic.description,
  );

  @override
  void dispose() {
    for (final c in [
      _title,
      _original,
      _author,
      _artist,
      _publisher,
      _genre,
      _description,
    ]) {
      c.dispose();
    }
    _seriesFocus.dispose();
    super.dispose();
  }

  String? _clean(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(comicRepositoryProvider);
    final seriesRepo = ref.read(seriesRepositoryProvider);
    final latest = await repo.getById(widget.comic.id) ?? widget.comic;
    final seriesName = _seriesName.text.trim();
    final seriesId = seriesName.isEmpty
        ? null
        : await seriesRepo.ensure(seriesName);
    final number = double.tryParse(
      _seriesNumber.text.trim().replaceAll(',', '.'),
    );
    await repo.update(
      latest.withEditedMetadata(
        seriesId: seriesId,
        seriesNumber: seriesId == null ? null : number,
        title: _title.text.trim(),
        originalTitle: _clean(_original),
        description: _clean(_description),
        author: _clean(_author),
        artist: _clean(_artist),
        publisher: _clean(_publisher),
        genre: _clean(_genre),
      ),
    );
    await seriesRepo.deleteEmpty();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      filled: false,
    );
    Widget field(TextEditingController c, String label, {int lines = 1}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: c,
            decoration: deco(label),
            minLines: lines,
            maxLines: lines == 1 ? 1 : 6,
            textCapitalization: TextCapitalization.sentences,
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Editar informações',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'As alterações ficam só no Komi; o arquivo original não é modificado.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _title,
                    decoration: deco('Título'),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Informe um título'
                        : null,
                  ),
                ),
                field(_original, 'Título original'),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: RawAutocomplete<String>(
                          textEditingController: _seriesName,
                          focusNode: _seriesFocus,
                          optionsBuilder: (v) {
                            final q = v.text.trim().toLowerCase();
                            final names =
                                ref.read(seriesNamesProvider).value?.values ??
                                const <String>[];
                            return q.isEmpty
                                ? const <String>[]
                                : names
                                      .where((n) => n.toLowerCase().contains(q))
                                      .take(6);
                          },
                          fieldViewBuilder:
                              (context, controller, focus, onSubmit) =>
                                  TextFormField(
                                    controller: controller,
                                    focusNode: focus,
                                    decoration: deco('Série'),
                                    textCapitalization:
                                        TextCapitalization.words,
                                  ),
                          optionsViewBuilder: (context, onSelected, options) =>
                              Align(
                                alignment: Alignment.topLeft,
                                child: Material(
                                  elevation: 4,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxHeight: 200,
                                      maxWidth: 280,
                                    ),
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: [
                                        for (final o in options)
                                          ListTile(
                                            dense: true,
                                            title: Text(o),
                                            onTap: () => onSelected(o),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _seriesNumber,
                          decoration: deco('Nº'),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty) return null;
                            return double.tryParse(t.replaceAll(',', '.')) ==
                                    null
                                ? 'Número'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                field(_author, 'Autor'),
                field(_artist, 'Artista'),
                field(_publisher, 'Editora'),
                field(_genre, 'Gênero'),
                field(_description, 'Descrição', lines: 3),
                FilledButton(onPressed: _save, child: const Text('Salvar')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
