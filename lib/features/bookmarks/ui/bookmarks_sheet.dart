import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/organization.dart';

final bookmarksProvider = StreamProvider.family<List<Bookmark>, int>(
  (ref, comicId) =>
      ref.watch(bookmarkRepositoryProvider).watchForComic(comicId),
);

/// Edita título e anotação de um marcador. Retorna `false` se cancelado.
Future<bool> showBookmarkEditor(
  BuildContext context,
  WidgetRef ref,
  Bookmark b,
) async {
  final result = await showDialog<(String?, String?)>(
    context: context,
    builder: (_) => _BookmarkDialog(bookmark: b),
  );
  if (result == null) return false;
  await ref
      .read(bookmarkRepositoryProvider)
      .update(b.id, title: result.$1, note: result.$2);
  return true;
}

/// Dono dos controladores, descartados só quando o diálogo sai da árvore.
class _BookmarkDialog extends StatefulWidget {
  const _BookmarkDialog({required this.bookmark});
  final Bookmark bookmark;

  @override
  State<_BookmarkDialog> createState() => _BookmarkDialogState();
}

class _BookmarkDialogState extends State<_BookmarkDialog> {
  late final _title = TextEditingController(text: widget.bookmark.title);
  late final _note = TextEditingController(text: widget.bookmark.note);

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _clean(String v) => v.trim().isEmpty ? null : v.trim();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Marcador — página ${widget.bookmark.page + 1}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Título',
              border: OutlineInputBorder(),
              filled: false,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Anotação',
              border: OutlineInputBorder(),
              filled: false,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, (_clean(_title.text), _clean(_note.text))),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

/// Lista de marcadores de uma obra (RF-028).
class BookmarkList extends ConsumerWidget {
  const BookmarkList({
    super.key,
    required this.comicId,
    required this.onOpen,
    this.shrinkWrap = false,
  });
  final int comicId;
  final ValueChanged<int> onOpen;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(bookmarksProvider(comicId)).value ?? const [];
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Nenhum marcador. No leitor, toque no ícone de marcador para criar um.',
        ),
      );
    }
    return ListView(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      children: [
        for (final b in list)
          ListTile(
            leading: CircleAvatar(
              child: Text(
                '${b.page + 1}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            title: Text(b.title ?? 'Página ${b.page + 1}'),
            subtitle: b.note == null
                ? null
                : Text(b.note!, maxLines: 3, overflow: TextOverflow.ellipsis),
            onTap: () => onOpen(b.page),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') {
                  showBookmarkEditor(context, ref, b);
                  return;
                }
                final repo = ref.read(bookmarkRepositoryProvider);
                repo.delete(b.id);
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: const Text('Marcador excluído'),
                      action: SnackBarAction(
                        label: 'Desfazer',
                        onPressed: () => repo.add(
                          b.comicId,
                          b.page,
                          title: b.title,
                          note: b.note,
                        ),
                      ),
                    ),
                  );
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar anotação')),
                PopupMenuItem(value: 'delete', child: Text('Excluir')),
              ],
            ),
          ),
      ],
    );
  }
}

/// Folha com os marcadores, usada dentro do leitor.
Future<void> showBookmarksSheet(
  BuildContext context, {
  required int comicId,
  required ValueChanged<int> onOpen,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Marcadores',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Flexible(
            child: BookmarkList(
              comicId: comicId,
              onOpen: (page) {
                Navigator.pop(context);
                onOpen(page);
              },
            ),
          ),
        ],
      ),
    ),
  ),
);
