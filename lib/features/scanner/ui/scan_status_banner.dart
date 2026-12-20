import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../domain/usecases/scan_library.dart';
import '../application/scan_controller.dart';
import '../../../shared/icons/komi_icon.dart';

/// Andamento e resumo do escaneamento (RF-003). Oculto quando ocioso.
class ScanStatusBanner extends ConsumerWidget {
  const ScanStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanControllerProvider);
    final controller = ref.read(scanControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: switch (state) {
        ScanIdle() => const SizedBox(width: double.infinity),
        ScanRunning(:final progress) => Card(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          color: scheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_title(progress), style: text.titleSmall),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: progress?.fraction),
                      if (progress?.currentPath != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          p.basename(progress!.currentPath!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                TextButton(
                  onPressed: controller.cancel,
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
        ScanFinished(:final summary) => Card(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          color: summary.issues.isEmpty
              ? scheme.primaryContainer
              : scheme.tertiaryContainer,
          child: ListTile(
            leading: KomiIcon(
              summary.cancelled
                  ? Icons.cancel_outlined
                  : summary.issues.isEmpty
                  ? Icons.check_circle_outline
                  : Icons.warning_amber_outlined,
            ),
            title: Text(
              summary.cancelled
                  ? 'Escaneamento cancelado'
                  : 'Escaneamento concluído',
            ),
            subtitle: Text(shortSummary(summary)),
            onTap: () => showScanSummary(context, summary),
            trailing: IconButton(
              tooltip: 'Fechar',
              icon: const KomiIcon(Icons.close),
              onPressed: controller.dismiss,
            ),
          ),
        ),
        ScanFailed(:final message) => Card(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          color: scheme.errorContainer,
          child: ListTile(
            leading: const KomiIcon(Icons.error_outline),
            title: const Text('Escaneamento interrompido por um erro'),
            subtitle: Text(
              'Obras já cadastradas foram mantidas.\n$message',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: 'Fechar',
              icon: const KomiIcon(Icons.close),
              onPressed: controller.dismiss,
            ),
          ),
        ),
      },
    );
  }

  String _title(ScanProgress? progress) {
    if (progress == null) return 'Preparando…';
    return switch (progress.stage) {
      ScanStage.checking => 'Verificando obras cadastradas…',
      ScanStage.listing =>
        'Procurando arquivos em ${p.basename(progress.folderPath)}…',
      ScanStage.processing =>
        'Processando ${progress.processed + 1} de ${progress.total}',
    };
  }
}

String shortSummary(ScanSummary s) {
  final parts = [
    '${s.added} nova${s.added == 1 ? '' : 's'}',
    if (s.relinked > 0)
      '${s.relinked} revinculada${s.relinked == 1 ? '' : 's'}',
    if (s.becameUnavailable > 0)
      '${s.becameUnavailable} indisponíve${s.becameUnavailable == 1 ? 'l' : 'is'}',
    if (s.issues.isNotEmpty) '${s.issues.length} com problema',
  ];
  return '${parts.join(' · ')} — toque para detalhes';
}

Future<void> showScanSummary(BuildContext context, ScanSummary s) {
  final secs = (s.duration.inMilliseconds / 1000).toStringAsFixed(1);
  Widget row(String label, int value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text('$value'),
      ],
    ),
  );

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Resumo do escaneamento'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            row('Pastas escaneadas', s.foldersScanned),
            row('Obras encontradas', s.found),
            row('Novas obras', s.added),
            row('Já estavam na biblioteca', s.alreadyInLibrary),
            row('Revinculadas (mudaram de lugar)', s.relinked),
            row('Ficaram indisponíveis', s.becameUnavailable),
            row('Voltaram a ficar disponíveis', s.becameAvailable),
            const SizedBox(height: 8),
            Text(
              'Duração: $secs s',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (s.issues.isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                'Itens com problema (${s.issues.length})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final issue in s.issues.take(100))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(p.basename(issue.path)),
                  subtitle: Text(issue.message),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
