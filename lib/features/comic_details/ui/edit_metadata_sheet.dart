import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';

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
  late final _title = TextEditingController(text: widget.comic.title);
  late final _original = TextEditingController(
    text: widget.comic.originalTitle,
  );
  late final _author = TextEditingController(text: widget.comic.author);
  late final _artist = TextEditingController(text: widget.comic.artist);
  late final _publisher = TextEditingController(text: widget.comic.publisher);
  late final _genre = TextEditingController(text: widget.comic.genre);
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
    super.dispose();
  }

  String? _clean(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(comicRepositoryProvider);
    final latest = await repo.getById(widget.comic.id) ?? widget.comic;
    await repo.update(
      latest.withEditedMetadata(
        title: _title.text.trim(),
        originalTitle: _clean(_original),
        description: _clean(_description),
        author: _clean(_author),
        artist: _clean(_artist),
        publisher: _clean(_publisher),
        genre: _clean(_genre),
      ),
    );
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
