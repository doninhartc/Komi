import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/core/errors/failures.dart';
import 'package:komi/data/update/update_service.dart';

Map<String, dynamic> _release({
  String tag = 'v1.2.0+5',
  String? url,
  Object? digest,
  String body = '',
}) => {
  'tag_name': tag,
  'body': body,
  'assets': [
    {
      'browser_download_url':
          url ??
          'https://github.com/doninhartc/Komi/releases/download/$tag/Komi.apk',
      'digest': digest,
      'size': 1000,
    },
  ],
};

void main() {
  test(
    'comparação de versões: número da versão primeiro, depois a compilação',
    () {
      bool n(String c, int cb, String i, int ib) => isNewerVersion(
        candidate: c,
        candidateBuild: cb,
        installed: i,
        installedBuild: ib,
      );
      expect(n('1.2.0', 1, '1.1.0', 9), isTrue);
      expect(n('1.1.0', 3, '1.1.0', 2), isTrue);
      expect(n('1.1.0', 2, '1.1.0', 2), isFalse);
      expect(n('1.0.9', 99, '1.1.0', 1), isFalse);
      expect(n('2.0', 1, '1.9.9', 1), isTrue);
    },
  );

  test('só aceita APK do release do próprio repositório, por https', () {
    expect(
      isTrustedApkUrl(
        'https://github.com/doninhartc/Komi/releases/download/v1/Komi.apk',
      ),
      isTrue,
    );
    expect(
      isTrustedApkUrl(
        'http://github.com/doninhartc/Komi/releases/download/v1/Komi.apk',
      ),
      isFalse,
    );
    expect(
      isTrustedApkUrl(
        'https://evil.com/doninhartc/Komi/releases/download/v1/Komi.apk',
      ),
      isFalse,
    );
    expect(
      isTrustedApkUrl(
        'https://github.com/outro/repo/releases/download/v1/Komi.apk',
      ),
      isFalse,
    );
    expect(
      isTrustedApkUrl(
        'https://github.com/doninhartc/Komi/releases/download/v1/leia.txt',
      ),
      isFalse,
    );
  });

  test('lê o release: versão, build, checksum (digest ou corpo) e notas', () {
    final a = parseLatestRelease(
      _release(digest: 'sha256:${'a' * 64}', body: 'Novidades: X'),
    )!;
    expect((a.version, a.build), ('1.2.0', 5));
    expect(a.sha256, 'a' * 64);
    expect(a.notes, 'Novidades: X');
    final b = parseLatestRelease(_release(body: 'Notas\nsha256: ${'b' * 64}'))!;
    expect(b.sha256, 'b' * 64);
    expect(b.notes, 'Notas');
    expect(parseLatestRelease(_release(url: 'https://evil.com/x.apk')), isNull);
    expect(parseLatestRelease({..._release(), 'prerelease': true}), isNull);
  });

  test('verificador: nova versão, já atualizado e sem release', () async {
    UpdateChecker c(int status, Map<String, dynamic>? body) => UpdateChecker(
      MockClient((r) async => http.Response(jsonEncode(body ?? {}), status)),
    );
    expect(
      await c(200, _release()).check(installed: '1.1.0', installedBuild: 2),
      isNotNull,
    );
    expect(
      await c(
        200,
        _release(tag: 'v1.1.0+2'),
      ).check(installed: '1.1.0', installedBuild: 2),
      isNull,
    );
    expect(
      await c(404, null).check(installed: '1.1.0', installedBuild: 2),
      isNull,
    );
    await expectLater(
      c(500, null).check(installed: '1.1.0', installedBuild: 2),
      throwsA(isA<OnlineFailure>()),
    );
  });
}
