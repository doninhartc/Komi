import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../app/router.dart';
import '../../../core/errors/failures.dart';
import '../../../data/providers.dart';
import '../../../domain/usecases/comic_importer.dart';
import '../../../domain/usecases/scan_planner.dart';
import '../../../shared/widgets/comic_tiles.dart';
import 'storage_access.dart';
import '../../../shared/icons/komi_icon.dart';

/// Adiciona uma obra individual sem cadastrar a pasta para escaneamento
/// (RF-073). Mesmas regras de identificação e duplicidade do RF-003.
Future<void> addComicManually(BuildContext context, WidgetRef ref) async {
  if (!await ensureStorageAccess(context, ref)) return;
  // Caminho real (não content://): o Komi tem "acesso a todos os arquivos"
  // (decisão D1) e lê as pastas com dart:io.
  // ignore: deprecated_member_use
  final dir = await FilePicker.getDirectoryPath(
    dialogTitle: 'Pasta onde está a obra',
  );
  if (dir == null || !context.mounted) return;

  final listing = await ref
      .read(fileSystemGatewayProvider)
      .listFiles(dir, recursive: false);
  final candidates = planScanCandidates(dir, listing.files);
  if (!context.mounted) return;
  if (candidates.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nenhum CBZ, CBR ou imagem nessa pasta.')),
    );
    return;
  }

  final chosen = await showModalBottomSheet<ScanCandidate>(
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
                'Escolha a obra',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in candidates)
                    ListTile(
                      leading: KomiIcon(
                        c.isFolder
                            ? Icons.photo_library_outlined
                            : Icons.archive_outlined,
                      ),
                      title: Text(
                        c.isFolder ? 'Imagens desta pasta' : p.basename(c.path),
                      ),
                      subtitle: Text(
                        c.isFolder
                            ? '${p.basename(c.path)} · ${c.imagePaths.length} imagens'
                            : formatLabel(c.type),
                      ),
                      onTap: () => Navigator.pop(context, c),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (chosen == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  messenger.showSnackBar(
    const SnackBar(
      content: Text('Adicionando…'),
      duration: Duration(seconds: 1),
    ),
  );
  try {
    final result = await ref.read(comicImporterProvider).import(chosen);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result.outcome) {
          ImportOutcome.added => 'Obra adicionada à biblioteca.',
          ImportOutcome.existing => 'Essa obra já estava na biblioteca.',
          ImportOutcome.relinked => 'Obra reencontrada e revinculada.',
        }),
      ),
    );
    await router.push(Routes.comic(result.comicId));
  } on Failure catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Não foi possível adicionar: ${e.message}')),
    );
  }
}
