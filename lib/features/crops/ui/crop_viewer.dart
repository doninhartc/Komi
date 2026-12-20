import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../app/router.dart';
import '../../../app/theme/colors.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/organization.dart';
import '../../library/application/library_providers.dart';
import '../../../core/errors/user_message.dart';
import '../../../shared/icons/komi_icon.dart';

/// Visualiza um recorte e permite compartilhar, exportar e excluir (RF-029).
class CropViewer extends ConsumerWidget {
  const CropViewer({super.key, required this.crop, this.justCreated = false});
  final PageCrop crop;
  final bool justCreated;

  Future<void> _share(String title) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(crop.imagePath, mimeType: 'image/png')],
      text: '$title — página ${crop.page + 1}',
    ),
  );

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    String title,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final system = ref.read(systemServiceProvider);
    try {
      if (!await system.canSaveToPictures()) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Nesta versão do Android, use "Compartilhar" para salvar a imagem.',
            ),
          ),
        );
        return;
      }
      final safe = title
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), '_');
      final name =
          '${safe.isEmpty ? 'recorte' : safe}_p${crop.page + 1}_${p.basenameWithoutExtension(crop.imagePath).split('_').last}.png';
      await system.saveImageToPictures(crop.imagePath, name);
      messenger.showSnackBar(
        SnackBar(content: Text('Salvo em Imagens/Komi/$name')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Não foi possível salvar. ${userMessage(e)}')),
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir recorte?'),
        content: const Text(
          'Somente o recorte é excluído; a página original não é afetada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(cropRepositoryProvider).delete(crop);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comic = ref.watch(comicByIdProvider(crop.comicId)).value;
    final title = comic?.title ?? 'Recorte';
    return Scaffold(
      backgroundColor: KomiColors.readerBackground,
      appBar: AppBar(
        backgroundColor: KomiColors.readerOverlay,
        foregroundColor: KomiColors.readerOnOverlay,
        title: Text(
          justCreated ? 'Recorte salvo' : title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Excluir',
            icon: const KomiIcon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              maxScale: 6,
              child: Center(child: Image.file(File(crop.imagePath))),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () => _share(title),
                    icon: const KomiIcon(Icons.share),
                    label: const Text('Compartilhar'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _export(context, ref, title),
                    icon: const KomiIcon(Icons.download),
                    label: const Text('Salvar em Imagens'),
                  ),
                  if (!justCreated && comic != null && comic.isAvailable)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.push(
                        Routes.reader(crop.comicId, page: crop.page),
                      ),
                      icon: const KomiIcon(Icons.chrome_reader_mode_outlined),
                      label: Text('Página ${crop.page + 1}'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
