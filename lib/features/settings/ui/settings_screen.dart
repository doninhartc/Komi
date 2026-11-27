import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
            leading: const Icon(Icons.chrome_reader_mode_outlined),
            title: const Text('Leitura'),
            subtitle: const Text(
              'Direção, páginas, ajuste da imagem, teclas de volume',
            ),
            onTap: () => context.push(Routes.readingSettings),
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Pastas da biblioteca'),
            subtitle: const Text('Diretórios escaneados'),
            onTap: () => context.push(Routes.folders),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(AppConstants.appName),
            subtitle: Text('Versão 1.0.0 — em desenvolvimento'),
          ),
        ],
      ),
    );
  }
}
