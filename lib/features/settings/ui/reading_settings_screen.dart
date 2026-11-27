import 'package:flutter/material.dart';

import 'reading_preferences_form.dart';

/// Ajustes → Leitura (RF-039).
class ReadingSettingsScreen extends StatelessWidget {
  const ReadingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leitura')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const ReadingPreferencesForm(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Valem para todas as obras, locais e online. O Bubble Zoom será '
              'configurado aqui quando estiver disponível.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
