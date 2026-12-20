import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../data/providers.dart';
import '../../../domain/entities/library_folder.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../home/application/home_providers.dart';
import '../../library/application/library_providers.dart';
import '../application/scan_controller.dart';
import 'scan_status_banner.dart';
import 'storage_access.dart';
import '../../../shared/widgets/error_view.dart';

/// Diretórios autorizados e escaneamento sob demanda (RF-003).
class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  Future<void> _addFolder(BuildContext context, WidgetRef ref) async {
    if (!await ensureStorageAccess(context, ref)) return;
    // Caminho real (não content://): o Komi tem "acesso a todos os arquivos"
    // (decisão D1) e lê as pastas com dart:io.
    // ignore: deprecated_member_use
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Escolha uma pasta de quadrinhos',
    );
    if (path == null || !context.mounted) return;

    if (path == '/' || !await Directory(path).exists()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível usar essa pasta. Escolha uma pasta do armazenamento interno ou do cartão.',
          ),
        ),
      );
      return;
    }

    final id = await ref.read(libraryFolderRepositoryProvider).add(path);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pasta "${p.basename(path)}" adicionada.'),
        action: SnackBarAction(
          label: 'Escanear',
          onPressed: () async {
            final folder =
                (await ref.read(libraryFolderRepositoryProvider).getAll())
                    .firstWhere((f) => f.id == id);
            await ref
                .read(scanControllerProvider.notifier)
                .start(only: [folder]);
          },
        ),
      ),
    );
  }

  Future<void> _scanAll(BuildContext context, WidgetRef ref) async {
    if (!await ensureStorageAccess(context, ref)) return;
    await ref.read(scanControllerProvider.notifier).start();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(libraryFoldersProvider);
    final scanning = ref.watch(scanControllerProvider) is ScanRunning;
    final hasFolders = folders.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pastas da biblioteca'),
        actions: [
          if (hasFolders)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.tonalIcon(
                onPressed: scanning ? null : () => _scanAll(context, ref),
                icon: const Icon(Icons.radar),
                label: const Text('Escanear'),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addFolder(context, ref),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('Adicionar pasta'),
      ),
      body: Column(
        children: [
          const ScanStatusBanner(),
          Expanded(
            child: folders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(libraryFoldersProvider),
              ),
              data: (list) => list.isEmpty
                  ? const EmptyState(
                      icon: Icons.create_new_folder_outlined,
                      title: 'Nenhuma pasta adicionada',
                      message:
                          'Adicione as pastas onde ficam seus CBZ, CBR ou '
                          'imagens. O escaneamento só acontece quando você pedir.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [
                        for (final f in list)
                          _FolderTile(folder: f, scanning: scanning),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FolderTile extends ConsumerWidget {
  const _FolderTile({required this.folder, required this.scanning});
  final LibraryFolder folder;
  final bool scanning;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover pasta?'),
        content: Text(
          '"${p.basename(folder.path)}" deixará de ser escaneada. As obras já '
          'cadastradas, o progresso e os arquivos originais não são afetados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(libraryFolderRepositoryProvider).remove(folder.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(comicsPerFolderProvider)[folder.id] ?? 0;
    final last = folder.lastScannedAt;
    final lastText = last == null
        ? 'Nunca escaneada'
        : 'Escaneada em ${MaterialLocalizations.of(context).formatShortDate(last)}';

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.folder),
            title: Text(p.basename(folder.path)),
            subtitle: Text(
              '${folder.path}\n$count obra${count == 1 ? '' : 's'} · $lastText',
            ),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'scan') {
                  if (!await ensureStorageAccess(context, ref)) return;
                  await ref
                      .read(scanControllerProvider.notifier)
                      .start(only: [folder]);
                } else if (v == 'remove') {
                  await _remove(context, ref);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'scan',
                  enabled: !scanning,
                  child: const Text('Escanear esta pasta'),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remover da lista'),
                ),
              ],
            ),
          ),
          SwitchListTile(
            dense: true,
            title: const Text('Incluir subpastas'),
            value: folder.recursive,
            onChanged: (v) => ref
                .read(libraryFolderRepositoryProvider)
                .setRecursive(folder.id, v),
          ),
        ],
      ),
    );
  }
}
