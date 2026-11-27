import 'package:flutter/services.dart';

enum VolumeKey { up, down }

/// Teclas físicas de volume para navegar no leitor (RF-012).
///
/// Só intercepta enquanto [enable] estiver ativo; o leitor liga ao abrir e
/// desliga ao fechar, ao ir para segundo plano e enquanto há diálogos abertos.
class VolumeKeyService {
  VolumeKeyService();

  static const _channel = MethodChannel('dev.komi/volume');

  Future<void> enable(void Function(VolumeKey key) onKey) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'key') {
        onKey(call.arguments == 'up' ? VolumeKey.up : VolumeKey.down);
      }
    });
    await _channel.invokeMethod<void>('setEnabled', true);
  }

  Future<void> disable() async {
    await _channel.invokeMethod<void>('setEnabled', false);
    _channel.setMethodCallHandler(null);
  }
}
