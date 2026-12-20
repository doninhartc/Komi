import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/icons/komi_icon.dart';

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
