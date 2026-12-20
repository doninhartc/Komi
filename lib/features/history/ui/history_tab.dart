import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/organization.dart';
import '../../../shared/widgets/comic_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/icons/komi_icon.dart';

final historyProvider = StreamProvider<List<HistoryEntry>>(
  (ref) => ref.watch(historyRepositoryProvider).watchRecent(),
);

/// Histórico de leitura (RF-025), agrupado por dia.
class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  String _dayLabel(BuildContext context, DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Hoje';
    if (diff == 1) return 'Ontem';
    return MaterialLocalizations.of(context).formatMediumDate(d);
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar histórico?'),
        content: const Text(
          'A lista de obras abertas será apagada. O progresso de leitura, '
          'os marcadores e as obras não são afetados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(historyRepositoryProvider).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hist = ref.watch(historyProvider);
    if (hist.isLoading && !hist.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hist.hasError && !hist.hasValue) {
      return ErrorView(
        error: hist.error!,
        onRetry: () => ref.invalidate(historyProvider),
      );
    }
    final entries = hist.value ?? const [];
    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.history,
        title: 'Nenhuma leitura ainda',
        message: 'As obras que você abrir no leitor aparecem aqui.',
      );
    }
    final time = MaterialLocalizations.of(context);
    final children = <Widget>[
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () => _clear(context, ref),
          icon: const KomiIcon(Icons.delete_sweep_outlined),
          label: const Text('Limpar histórico'),
        ),
      ),
    ];
    String? lastDay;
    for (final e in entries) {
      final day = _dayLabel(context, e.openedAt);
      if (day != lastDay) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(day, style: Theme.of(context).textTheme.titleSmall),
          ),
        );
        lastDay = day;
      }
      final page = e.currentPage == null
          ? ''
          : 'Página ${e.currentPage! + 1} de ${e.comic.pageCount} · ';
      children.add(
        Dismissible(
          key: ValueKey('h${e.comic.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Theme.of(context).colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const KomiIcon(Icons.delete_outline),
          ),
          onDismissed: (_) {
            final repo = ref.read(historyRepositoryProvider);
            repo.removeComic(e.comic.id);
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: const Text('Removido do histórico'),
                  action: SnackBarAction(
                    label: 'Desfazer',
                    onPressed: () => repo.restore(e.comic.id, e.openedAt),
                  ),
                ),
              );
          },
          child: ListTile(
            leading: SizedBox(
              width: 40,
              child: ComicCover(
                comic: e.comic,
                showBadges: false,
                borderRadius: 4,
              ),
            ),
            title: Text(
              e.comic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '$page${time.formatTimeOfDay(TimeOfDay.fromDateTime(e.openedAt))}',
            ),
            onTap: () => context.push(
              e.comic.isAvailable
                  ? Routes.reader(e.comic.id)
                  : Routes.comic(e.comic.id),
            ),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: children,
    );
  }
}
