import 'package:flutter/services.dart';

/// Arquivo achado numa pasta escolhida no seletor do Android (Drive etc.).
class SafFile {
  const SafFile(this.name, this.uri, this.size);
  final String name;
  final String uri;
  final int? size;
}

/// Lê pastas do seletor do Android (inclusive Google Drive) e copia os
/// arquivos para o app, sem pedir permissão ampla nem escopo do Google.
abstract interface class SafService {
  Future<List<SafFile>> list(String treeUri);

  /// Copia o documento para [dest]; devolve os bytes copiados.
  Future<int> copy(String uri, String dest);
}

class PlatformSafService implements SafService {
  const PlatformSafService();
  static const _channel = MethodChannel('dev.komi/saf');

  @override
  Future<List<SafFile>> list(String treeUri) async {
    final r =
        await _channel.invokeListMethod<Map<Object?, Object?>>('list', {
          'tree': treeUri,
        }) ??
        const [];
    return [
      for (final m in r)
        SafFile(
          m['name']! as String,
          m['uri']! as String,
          (m['size'] as num?)?.toInt(),
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<int> copy(String uri, String dest) async =>
      (await _channel.invokeMethod<num>('copy', {
        'uri': uri,
        'dest': dest,
      }))?.toInt() ??
      0;
}
