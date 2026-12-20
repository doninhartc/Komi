import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../shared/icons/komi_icon.dart';

/// Garante o acesso de leitura ao armazenamento, explicando antes por que ele
/// é necessário. Retorna `true` se concedido.
Future<bool> ensureStorageAccess(BuildContext context, WidgetRef ref) async {
  final service = ref.read(storagePermissionProvider);
  if (await service.hasAccess()) return true;
  if (!context.mounted) return false;

  final proceed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const KomiIcon(Icons.folder_shared_outlined),
      title: const Text('Acesso aos arquivos'),
      content: const Text(
        'Para encontrar seus quadrinhos, o Komi precisa de permissão para ler '
        'os arquivos do aparelho.\n\n'
        'O Komi apenas lê: nunca renomeia, move, altera ou exclui seus arquivos.\n\n'
        'Na próxima tela, ative "Permitir acesso para gerenciar todos os '
        'arquivos" e volte ao Komi.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Agora não'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Continuar'),
        ),
      ],
    ),
  );
  if (proceed != true) return false;

  final granted = await service.request();
  if (!granted && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Sem acesso aos arquivos, não é possível escanear pastas.',
        ),
      ),
    );
  }
  return granted;
}
