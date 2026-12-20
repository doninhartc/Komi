import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/string_extensions.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../library/application/library_providers.dart';
import '../../../shared/icons/komi_icon.dart';

/// Seleção múltipla de obras da biblioteca, com pesquisa.
Future<List<int>> showComicPicker(
  BuildContext context, {
  Set<int> exclude = const {},
  String title = 'Escolher obras',
}) async {
  final result = await showModalBottomSheet<List<int>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _Picker(exclude: exclude, title: title),
  );
  return result ?? const [];
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.exclude, required this.title});
  final Set<int> exclude;
  final String title;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  final _selected = <int>{};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final comics = (ref.watch(allComicsProvider).value ?? const [])
        .where(
          (c) =>
              !widget.exclude.contains(c.id) && c.title.matchesSearch(_query),
        )
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton(
                    onPressed: _selected.isEmpty
                        ? null
                        : () => Navigator.pop(context, _selected.toList()),
                    child: Text(
                      _selected.isEmpty
                          ? 'Adicionar'
                          : 'Adicionar (${_selected.length})',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Pesquisar por título',
                  prefixIcon: KomiIcon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: comics.isEmpty
                  ? const Center(child: Text('Nenhuma obra disponível.'))
                  : ListView.builder(
                      itemCount: comics.length,
                      itemBuilder: (context, i) {
                        final c = comics[i];
                        return CheckboxListTile(
                          value: _selected.contains(c.id),
                          onChanged: (v) => setState(
                            () => v == true
                                ? _selected.add(c.id)
                                : _selected.remove(c.id),
                          ),
                          secondary: SizedBox(
                            width: 36,
                            child: ComicCover(
                              comic: c,
                              showBadges: false,
                              borderRadius: 4,
                            ),
                          ),
                          title: Text(
                            c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
