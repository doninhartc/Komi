import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../data/providers.dart';

/// Chave da preferência que marca a boas-vindas como concluída.
const onboardingDonePrefKey = 'onboarding.done';

/// Primeira tela do app. O login com Google é um convite, nunca uma exigência:
/// "Continuar sem conta" tem o mesmo peso visual e leva ao app completo.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _finish() async {
    await ref
        .read(preferencesRepositoryProvider)
        .set(onboardingDonePrefKey, '1');
    if (mounted) context.go(Routes.home);
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref.read(googleAuthProvider).signIn();
      await ref.read(accountRepositoryProvider).connect(user);
      await _finish();
    } catch (e) {
      final cancelled = e.toString().toLowerCase().contains('cancel');
      if (mounted) {
        setState(() {
          _busy = false;
          _error = cancelled ? null : 'Não foi possível entrar agora. Você pode continuar sem conta e entrar depois em Ajustes.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Text(
                'KOMI',
                style: text.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Seus quadrinhos, num lugar só.',
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 3),
              FilledButton.icon(
                onPressed: _busy ? null : _google,
                icon: const Icon(Icons.login),
                label: const Text('Continuar com Google'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 48),
                ),
                onPressed: _busy ? null : _finish,
                child: const Text('Continuar sem conta'),
              ),
              const SizedBox(height: 12),
              Text(
                'Com a conta, seu progresso e favoritos ficam guardados no seu Drive. '
                'Sem conta, tudo funciona igual, só neste aparelho.',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
