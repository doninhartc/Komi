import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/failures.dart';

/// Repositório de onde saem as atualizações (releases públicos do GitHub).
const kUpdateRepo = 'doninhartc/Komi';

/// Uma versão publicada.
class AppRelease {
  const AppRelease({
    required this.version,
    required this.build,
    required this.apkUrl,
    this.sha256,
    this.notes = '',
    this.sizeBytes,
  });

  final String version;
  final int build;
  final String apkUrl;
  final String? sha256;
  final String notes;
  final int? sizeBytes;

  String get label => '$version ($build)';
}

/// Versão do app: "1.1.0" + número da compilação.
({List<int> parts, int build}) parseVersion(String version, [String? build]) {
  final v = version.split('+');
  final parts = [for (final p in v.first.split('.')) int.tryParse(p) ?? 0];
  while (parts.length < 3) {
    parts.add(0);
  }
  return (
    parts: parts,
    build: int.tryParse(build ?? (v.length > 1 ? v[1] : '')) ?? 0,
  );
}

/// Verdadeiro se [candidate] é mais nova que a instalada.
bool isNewerVersion({
  required String candidate,
  required int candidateBuild,
  required String installed,
  required int installedBuild,
}) {
  final a = parseVersion(candidate).parts;
  final b = parseVersion(installed).parts;
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return candidateBuild > installedBuild;
}

/// Só aceita baixar APK dos releases do próprio repositório, por https.
bool isTrustedApkUrl(String url) {
  final u = Uri.tryParse(url);
  return u != null &&
      u.scheme == 'https' &&
      u.host == 'github.com' &&
      u.path.startsWith('/$kUpdateRepo/releases/download/') &&
      u.path.endsWith('.apk');
}

/// Lê a resposta de `releases/latest` do GitHub. Etiqueta no formato
/// `v1.1.0+3`. Devolve nulo se não houver APK confiável.
AppRelease? parseLatestRelease(Map<String, dynamic> json) {
  final tag = (json['tag_name'] as String? ?? '').replaceFirst(
    RegExp('^v'),
    '',
  );
  if (tag.isEmpty || json['draft'] == true || json['prerelease'] == true)
    return null;
  final v = parseVersion(tag);
  for (final a in (json['assets'] as List? ?? const [])) {
    final url = a['browser_download_url'] as String? ?? '';
    if (!isTrustedApkUrl(url)) continue;
    final digest = (a['digest'] as String?)?.replaceFirst('sha256:', '');
    final body = json['body'] as String? ?? '';
    final fromBody = RegExp(r'sha256:\s*([0-9a-fA-F]{64})')
        .firstMatch(body)
        ?.group(1);
    return AppRelease(
      version: v.parts.join('.'),
      build: v.build,
      apkUrl: url,
      sha256: (digest != null && digest.length == 64) ? digest : fromBody,
      notes: body.replaceAll(RegExp(r'sha256:\s*[0-9a-fA-F]{64}'), '').trim(),
      sizeBytes: a['size'] as int?,
    );
  }
  return null;
}

/// Consulta o GitHub (API pública, sem chave) pela versão mais nova.
class UpdateChecker {
  UpdateChecker(this._http);
  final http.Client _http;

  /// A versão mais nova que a instalada, ou nulo se já está atualizada.
  Future<AppRelease?> check({
    required String installed,
    required int installedBuild,
  }) async {
    final http.Response r;
    try {
      r = await _http
          .get(
            Uri.parse(
              'https://api.github.com/repos/$kUpdateRepo/releases/latest',
            ),
            headers: {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Komi',
            },
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw OnlineFailure('Sem conexão para buscar atualização.', cause: e);
    }
    if (r.statusCode == 404) return null; // ainda não há nenhum release
    if (r.statusCode != 200)
      throw OnlineFailure('O GitHub respondeu com erro (${r.statusCode}).');
    final rel = parseLatestRelease(
      jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>,
    );
    if (rel == null) return null;
    return isNewerVersion(
          candidate: rel.version,
          candidateBuild: rel.build,
          installed: installed,
          installedBuild: installedBuild,
        )
        ? rel
        : null;
  }
}
