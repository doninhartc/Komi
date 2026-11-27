import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../domain/usecases/library_query.dart';
import '../application/library_providers.dart';

Future<void> showFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _FilterSheet(),
    );

/// Filtros combinados da biblioteca (RF-001).
class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(libraryQueryProvider);
    final notifier = ref.read(libraryQueryProvider.notifier);
    final folders = ref.watch(libraryFoldersProvider).value ?? const [];
    final text = Theme.of(context).textTheme;

    Widget chips(List<LibraryFilter> filters) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final f in filters)
          FilterChip(
            label: Text(f.label),
            selected: query.filters.contains(f),
            onSelected: (_) => notifier.toggleFilter(f),
          ),
      ],
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Filtros', style: text.titleLarge)),
                TextButton(
                  onPressed: query.activeFilterCount == 0
                      ? null
                      : notifier.clearFilters,
                  child: const Text('Limpar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Estado', style: text.titleSmall),
            const SizedBox(height: 4),
            chips(LibraryFilter.statusFilters),
            const SizedBox(height: 16),
            Text('Formato', style: text.titleSmall),
            const SizedBox(height: 4),
            chips(LibraryFilter.formatFilters),
            if (folders.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Pasta', style: text.titleSmall),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final f in folders)
                    ChoiceChip(
                      label: Text(p.basename(f.path)),
                      selected: query.folderId == f.id,
                      onSelected: (on) => notifier.setFolder(on ? f.id : null),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
