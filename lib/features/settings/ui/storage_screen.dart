import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../shared/icons/komi_icon.dart';

/// Ajustes → Armazenamento: quanto o cache de leitura ocupa e como limpar.
class StorageScreen extends ConsumerStatefulWidget {
  const StorageScreen({super.key});

  @override
  ConsumerState<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends ConsumerState<StorageScreen> {
  late Future<int> _size = ref.read(extractionCacheProvider).sizeInBytes();
  bool _busy = false;

  String _fmt(int b) => b < 1024 * 1024
      ? '${(b / 1024).round()} KB'
      : b < 1024 * 1024 * 1024
      ? '${(b / 1024 / 1024).toStringAsFixed(1)} MB'
      : '${(b / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';

  Future<void> _clear() async {
    setState(() => _busy = true);
    await ref.read(extractionCacheProvider).clear();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _size = ref.read(extractionCacheProvider).sizeInBytes();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cache limpo. Suas obras continuam na biblioteca.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Armazenamento')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FutureBuilder<int>(
          future: _size,
          builder: (context, snap) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const KomiIcon(Icons.storage_outlined),
            title: const Text('Cache de leitura'),
            subtitle: Text(
              snap.hasData
                  ? '${_fmt(snap.data!)} de no máximo 1 GB'
                  : 'Calculando…',
            ),
          ),
        ),
        const Text(
          'São as páginas das últimas obras abertas, guardadas para abrir rápido. '
          'Limpar não apaga seus quadrinhos nem seu progresso.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy ? null : _clear,
          icon: const KomiIcon(Icons.delete_sweep_outlined),
          label: const Text('Limpar cache'),
        ),
      ],
    ),
  );
}
