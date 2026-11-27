import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

/// Configurações (RF-039, RF-040). Preferências de leitura chegam na fase 3.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.chrome_reader_mode_outlined),
            title: Text('Leitura'),
            subtitle: Text('Disponível em breve'),
            enabled: false,
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(AppConstants.appName),
            subtitle: Text('Versão 1.0.0 — em desenvolvimento'),
          ),
        ],
      ),
    );
  }
}
