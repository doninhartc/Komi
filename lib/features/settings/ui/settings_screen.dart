import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/errors/user_message.dart';
import '../../update/update_ui.dart';
import '../../../shared/icons/komi_icon.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_constants.dart';

/// Ajustes (RF-039, RF-040).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          ListTile(
            leading: const KomiIcon(Icons.account_circle_outlined),
            title: const Text('Conta Google'),
            subtitle: const Text('Opcional: guarda seu progresso no Drive'),
            onTap: () => context.push(Routes.account),
          ),
          ListTile(
            leading: const KomiIcon(Icons.chrome_reader_mode_outlined),
            title: const Text('Leitura'),
            subtitle: const Text('Bubble Zoom, direção, páginas'),
            onTap: () => context.push(Routes.readingSettings),
          ),
          ListTile(
            leading: const KomiIcon(Icons.folder_outlined),
            title: const Text('Pastas da biblioteca'),
            subtitle: const Text('Onde estão seus quadrinhos'),
            onTap: () => context.push(Routes.folders),
          ),
          ListTile(
            leading: const KomiIcon(Icons.storage_outlined),
            title: const Text('Armazenamento'),
            subtitle: const Text('Cache de leitura e limpeza'),
            onTap: () => context.push(Routes.storage),
          ),
          ListTile(
            leading: const KomiIcon(Icons.help_outline),
            title: const Text('Ajuda e feedback'),
            subtitle: const Text(
              'Perguntas frequentes e enviar problema ou ideia',
            ),
            onTap: () => context.push(Routes.help),
          ),
          const _UpdateTile(),
          const _VersionTile(),
        ],
      ),
    );
  }
}

/// Versão lida do app instalado (não fica mais fixa no código).
class _VersionTile extends StatelessWidget {
  const _VersionTile();

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
    future: PackageInfo.fromPlatform(),
    builder: (context, snap) {
      final v = snap.data;
      return ListTile(
        leading: const KomiIcon(Icons.info_outline),
        title: const Text(AppConstants.appName),
        subtitle: Text(
          v == null ? '' : 'Versão ${v.version} (${v.buildNumber})',
        ),
      );
    },
  );
}

/// Ajustes → Buscar atualização (também mostra se já há uma esperando).
class _UpdateTile extends ConsumerStatefulWidget {
  const _UpdateTile();

  @override
  ConsumerState<_UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends ConsumerState<_UpdateTile> {
  bool _busy = false;

  Future<void> _check() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await checkUpdateNow(ref);
      if (!mounted) return;
      if (r == null) {
        final v = await ref.read(installedVersionProvider.future);
        messenger.showSnackBar(
          SnackBar(
            content: Text('Você já está na versão mais nova (${v.version}).'),
          ),
        );
      } else {
        await showUpdateDialog(context, r);
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessage(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nova = ref.watch(availableUpdateProvider).value;
    return ListTile(
      leading: const KomiIcon(Icons.download),
      title: const Text('Buscar atualização'),
      subtitle: Text(
        nova == null
            ? 'Vê se há uma versão nova do Komi'
            : 'Versão ${nova.version} disponível',
      ),
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _busy ? null : _check,
    );
  }
}
