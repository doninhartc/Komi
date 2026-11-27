import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Acesso de leitura ao armazenamento (decisão D1: "acesso a todos os
/// arquivos" no Android 11+). Implementado no canal nativo `dev.komi/system`.
class StoragePermissionService {
  const StoragePermissionService();

  static const _channel = MethodChannel('dev.komi/system');

  Future<bool> hasAccess() async =>
      await _channel.invokeMethod<bool>('hasStorageAccess') ?? false;

  /// Solicita o acesso. No Android 11+ o sistema abre uma tela de ajustes;
  /// aguardamos o app voltar ao primeiro plano e verificamos de novo.
  Future<bool> request() async {
    if (await hasAccess()) return true;
    final immediate = await _channel.invokeMethod<bool?>(
      'requestStorageAccess',
    );
    if (immediate != null) return immediate;

    final resumed = Completer<void>();
    final listener = AppLifecycleListener(
      onResume: () {
        if (!resumed.isCompleted) resumed.complete();
      },
    );
    try {
      await resumed.future.timeout(const Duration(minutes: 10));
    } on TimeoutException {
      // Usuário não voltou; trata como negado.
    } finally {
      listener.dispose();
    }
    return hasAccess();
  }
}
