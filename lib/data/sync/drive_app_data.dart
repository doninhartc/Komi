import 'dart:convert';

import 'package:http/http.dart' as http;

/// Cliente mínimo da pasta oculta `appDataFolder` do Drive (escopo
/// `drive.appdata`). Só o app enxerga esses arquivos.
class DriveAppData {
  DriveAppData(this._client, this._token);
  final http.Client _client;

  /// Token de acesso atual; nulo quando a conta perdeu a autorização.
  final Future<String?> Function() _token;

  static const _api = 'https://www.googleapis.com/drive/v3/files';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3/files';

  Future<Map<String, String>> _headers() async {
    final t = await _token();
    if (t == null) throw StateError('Sem autorização do Drive');
    return {'Authorization': 'Bearer $t'};
  }

  void _ok(http.BaseResponse r) {
    if (r.statusCode >= 300) {
      throw http.ClientException('Drive respondeu ${r.statusCode}');
    }
  }

  /// Nome → id dos arquivos da pasta do app.
  Future<Map<String, String>> list() async {
    final r = await _client.get(
      Uri.parse(
        '$_api?spaces=appDataFolder&pageSize=100&fields=files(id,name)',
      ),
      headers: await _headers(),
    );
    _ok(r);
    final files = (jsonDecode(r.body) as Map)['files'] as List;
    return {for (final f in files) f['name'] as String: f['id'] as String};
  }

  Future<List<int>> download(String id) async {
    final r = await _client.get(
      Uri.parse('$_api/$id?alt=media'),
      headers: await _headers(),
    );
    _ok(r);
    return r.bodyBytes;
  }

  /// Cria o arquivo ou atualiza o conteúdo se [existingId] já existir.
  Future<void> put(String name, List<int> bytes, {String? existingId}) async {
    final h = await _headers();
    if (existingId != null) {
      final r = await _client.patch(
        Uri.parse('$_upload/$existingId?uploadType=media'),
        headers: {...h, 'Content-Type': 'application/octet-stream'},
        body: bytes,
      );
      return _ok(r);
    }
    const boundary = 'komi-sync-boundary';
    final meta = jsonEncode({
      'name': name,
      'parents': ['appDataFolder'],
    });
    final body = <int>[
      ...utf8.encode(
        '--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n'
        '$meta\r\n--$boundary\r\nContent-Type: application/octet-stream\r\n\r\n',
      ),
      ...bytes,
      ...utf8.encode('\r\n--$boundary--'),
    ];
    final r = await _client.post(
      Uri.parse('$_upload?uploadType=multipart'),
      headers: {...h, 'Content-Type': 'multipart/related; boundary=$boundary'},
      body: body,
    );
    _ok(r);
  }

  /// "Apagar meus dados da nuvem".
  Future<void> delete(String id) async => _ok(
    await _client.delete(Uri.parse('$_api/$id'), headers: await _headers()),
  );
}
