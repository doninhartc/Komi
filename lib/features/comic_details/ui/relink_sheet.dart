import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/comic.dart';
import '../../../domain/enums/source_type.dart';
import '../../../domain/usecases/relink_comic.dart';
import '../../scanner/ui/storage_access.dart';
import '../../../core/errors/user_message.dart';
import '../../../shared/icons/komi_icon.dart';

/// Localizar novamente o arquivo de uma obra (RF-005): o usuário escolhe a
/// pasta onde ele está agora; o Komi sugere o arquivo com o mesmo conteúdo.
Future<void> showRelinkSheet(BuildContext context, Comic comic) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RelinkSheet(comic: comic),
    );

class _RelinkSheet extends ConsumerStatefulWidget {
  const _RelinkSheet({required this.comic});
  final Comic comic;

  @override
  ConsumerState<_RelinkSheet> createState() => _RelinkSheetState();
}

class _RelinkSheetState extends ConsumerState<_RelinkSheet> {
  String? _dir;
  List<RelinkOption>? _options;
  bool _busy = false;
  String? _error;

  bool get _isFolder => widget.comic.sourceType == SourceType.localFolder;

  Future<void> _pick() async {
    if (!await ensureStorageAccess(context, ref)) return;
    // Caminho real (não content://): o Komi tem "acesso a todos os arquivos"
    // (decisão D1) e lê as pastas com dart:io.
    // ignore: deprecated_member_use
    final dir = await FilePicker.getDirectoryPath(
      dialogTitle: _isFolder
          ? 'Pasta que contém a obra'
          : 'Pasta onde está o arquivo',
    );
    if (dir == null) return;
    setState(() {
      _dir = dir;
      _busy = true;
      _error = null;
      _options = null;
    });
    try {
      final options = await ref
          .read(relinkComicProvider)
          .optionsIn(widget.comic, dir);
      setState(() => _options = options);
    } catch (e) {
      setState(() => _error = userMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _apply(RelinkOption option) async {
    if (!option.matches) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Conteúdo diferente'),
          content: Text(
            '"${option.name}" não parece ser o mesmo arquivo. Vincular mesmo '
            'assim? O progresso salvo pode não corresponder às páginas.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Vincular'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(relinkComicProvider).apply(widget.comic, option.candidate);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${widget.comic.title}" vinculada a ${option.name}.'),
        ),
      );
    } on Failure catch (e) {
      setState(() => _error = userMessage(e));
    } catch (e) {
      setState(() => _error = userMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Localizar arquivo', style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Escolha a pasta onde "${widget.comic.title}" está agora. '
                'O progresso e as informações serão mantidos.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _busy ? null : _pick,
                icon: const KomiIcon(Icons.folder_open),
                label: Text(
                  _dir == null ? 'Escolher pasta' : 'Escolher outra pasta',
                ),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_options != null && !_busy) ...[
                const SizedBox(height: 12),
                if (_options!.isEmpty)
                  const Text('Nenhuma obra compatível nessa pasta.')
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final o in _options!)
                          ListTile(
                            leading: KomiIcon(
                              o.matches ? Icons.verified : Icons.help_outline,
                            ),
                            title: Text(o.name),
                            subtitle: Text(
                              o.matches
                                  ? 'Mesmo conteúdo'
                                  : 'Conteúdo diferente',
                            ),
                            onTap: () => _apply(o),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
