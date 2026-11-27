import 'package:flutter/services.dart';

/// Recursos nativos gerais (canal `dev.komi/system`).
class SystemService {
  const SystemService();
  static const _channel = MethodChannel('dev.komi/system');

  Future<int> sdkInt() async => await _channel.invokeMethod<int>('sdkInt') ?? 0;

  /// Android 10+: grava em Imagens/Komi sem permissão adicional.
  Future<bool> canSaveToPictures() async => await sdkInt() >= 29;

  /// Copia [path] para Imagens/Komi com o nome [name]. Retorna `false` se a
  /// versão do Android não permitir.
  Future<bool> saveImageToPictures(String path, String name) async =>
      await _channel.invokeMethod<bool>('saveImageToPictures', {
        'path': path,
        'name': name,
      }) ??
      false;
}
