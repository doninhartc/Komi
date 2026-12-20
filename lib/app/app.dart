import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../data/providers.dart';
import '../features/onboarding/ui/welcome_screen.dart';
import '../features/reader/application/reader_providers.dart';
import '../features/scanner/application/scan_controller.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class KomiApp extends ConsumerStatefulWidget {
  const KomiApp({super.key});

  @override
  ConsumerState<KomiApp> createState() => _KomiAppState();
}

class _KomiAppState extends ConsumerState<KomiApp> {
  late final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    _start();
    unawaited(_autoScan());
    unawaited(_autoSync());
  }

  /// Sincroniza ao abrir, só se a pessoa ligou a sincronização. Falha de rede
  /// ou de autorização nunca atrapalha a leitura.
  Future<void> _autoSync() async {
    try {
      final acc = await ref.read(accountRepositoryProvider).watch().first;
      if (acc?.syncEnabled == true) await ref.read(syncServiceProvider).run();
    } catch (_) {}
  }

  /// Primeiro uso: boas-vindas. Depois disso, retoma o leitor se o Android
  /// encerrou o app com ele aberto.
  Future<void> _start() async {
    final prefs = ref.read(preferencesRepositoryProvider);
    final done = await prefs.get(onboardingDonePrefKey);
    if (!mounted) return;
    if (done == null) {
      _router.go(Routes.welcome);
      return;
    }
    await _reopenReader();
  }

  /// Se o Android encerrou o app com o leitor aberto, volta direto para a
  /// mesma obra; a posição é restaurada pelo progresso salvo (RF-011).
  Future<void> _reopenReader() async {
    final value = await ref
        .read(preferencesRepositoryProvider)
        .get(openReaderPrefKey);
    final id = int.tryParse(value ?? '');
    if (id != null && mounted) unawaited(_router.push(Routes.reader(id)));
  }

  /// Ao abrir o app, confere as pastas cadastradas e traz só as obras novas
  /// (repetidas são ignoradas pelo hash). Só roda se o acesso aos arquivos já
  /// foi concedido: nunca abre pedido de permissão sozinho (RN-002, v2.1).
  Future<void> _autoScan() async {
    try {
      if (!await ref.read(storagePermissionProvider).hasAccess()) return;
      if (!mounted) return;
      await ref.read(scanControllerProvider.notifier).start();
    } catch (
      _
    ) {} // sem canal da plataforma (testes) ou sem pastas: segue sem escanear
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark, // visual estilo Netflix: escuro por padrão
      routerConfig: _router,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
