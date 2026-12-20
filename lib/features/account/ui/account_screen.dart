import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../shared/icons/komi_icon.dart';

/// Ajustes → Conta Google. Opcional: sem conta o app funciona igual.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      // Cancelar o seletor de contas também cai aqui; não é um erro para mostrar.
      final cancelled = e.toString().toLowerCase().contains('cancel');
      if (mounted && !cancelled) {
        setState(
          () => _error = 'Não foi possível concluir. Verifique a conexão.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountProvider).value;
    final repo = ref.read(accountRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Conta Google')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (account == null) ...[
            Text(
              'Entre para guardar seu progresso e seus favoritos no seu '
              'próprio Google Drive. Os quadrinhos não saem do aparelho.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      final user = await ref.read(googleAuthProvider).signIn();
                      await repo.connect(user);
                    }),
              icon: const KomiIcon(Icons.login),
              label: const Text('Entrar com Google'),
            ),
          ] else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: KomiIcon(Icons.person)),
              title: Text(account.displayName ?? account.email),
              subtitle: Text(account.email),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sincronizar entre aparelhos'),
              subtitle: const Text('Progresso, favoritos e ajustes'),
              value: account.syncEnabled,
              onChanged: (v) => repo.setSyncEnabled(v),
            ),
            if (account.syncEnabled) ...[
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        final n = await ref.read(syncServiceProvider).run();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                n == 0
                                    ? 'Sincronizado. Nenhum outro aparelho ainda.'
                                    : 'Sincronizado com $n aparelho(s).',
                              ),
                            ),
                          );
                        }
                      }),
                icon: const KomiIcon(Icons.sync),
                label: const Text('Sincronizar agora'),
              ),
              if (account.lastSyncAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Última vez: ${account.lastSyncAt!.toLocal().toString().substring(0, 16)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(ref.read(syncServiceProvider).deleteCloudData),
                child: const Text('Apagar meus dados da nuvem'),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      await ref.read(googleAuthProvider).signOut();
                      await repo.disconnect();
                    }),
              child: const Text('Sair da conta'),
            ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
