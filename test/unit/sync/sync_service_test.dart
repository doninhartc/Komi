import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/repositories/drift_comic_repository.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/sync/drive_app_data.dart';
import 'package:komi/data/sync/sync_service.dart';

import '../database/test_database.dart';

/// Drive falso em memória: só a pasta appData, com os 4 verbos usados.
MockClient fakeDrive(Map<String, List<int>> files, Map<String, String> ids) {
  return MockClient((req) async {
    final u = req.url;
    if (req.headers['Authorization'] != 'Bearer tok') {
      return http.Response('', 401);
    }
    if (req.method == 'GET' && u.queryParameters['spaces'] == 'appDataFolder') {
      return http.Response(
        jsonEncode({
          'files': [
            for (final e in ids.entries) {'name': e.key, 'id': e.value},
          ],
        }),
        200,
      );
    }
    if (req.method == 'GET') {
      final name = ids.entries.firstWhere(
        (e) => e.value == u.pathSegments.last,
      );
      return http.Response.bytes(files[name.key]!, 200);
    }
    if (req.method == 'POST') {
      // Multipart: o nome está no JSON de metadados.
      final text = latin1.decode(req.bodyBytes);
      final name = RegExp(r'"name":"([^"]+)"').firstMatch(text)!.group(1)!;
      final start = text.indexOf('octet-stream\r\n\r\n') + 16;
      final end = text.lastIndexOf('\r\n--komi-sync-boundary--');
      ids[name] = 'id-$name';
      files[name] = latin1.encode(text.substring(start, end));
      return http.Response('{}', 200);
    }
    if (req.method == 'PATCH') {
      final name = ids.entries.firstWhere(
        (e) => e.value == u.pathSegments.last,
      );
      files[name.key] = req.bodyBytes;
      return http.Response('{}', 200);
    }
    return http.Response('', 404);
  });
}

void main() {
  test('dois aparelhos trocam favorito pela pasta falsa do Drive', () async {
    final files = <String, List<int>>{};
    final ids = <String, String>{};
    final a = createTestDatabase();
    final b = createTestDatabase();
    DriveAppData drive() =>
        DriveAppData(fakeDrive(files, ids), () async => 'tok');
    final svcA = SyncService(a, drive(), DriftPreferencesRepository(a));
    final svcB = SyncService(b, drive(), DriftPreferencesRepository(b));

    final id = await DriftComicRepository(a)
        .insert(sampleDraft('Akira', fingerprint: 'fp'));
    await DriftComicRepository(a).setFavorite(id, true);

    expect(await svcA.run(), 0); // ninguém mais na nuvem
    expect(ids.keys.single, startsWith('komi-sync-'));
    expect(await svcB.run(), 1); // B recebe o arquivo de A
    final got = await b.select(b.comics).getSingle();
    expect(got.isFavorite, isTrue);
    expect(got.isAvailable, isFalse);

    expect(await svcB.run(), 1); // segunda rodada é idempotente
    expect(ids, hasLength(2)); // atualiza o próprio arquivo, não cria outro
    await a.close();
    await b.close();
  });

  test('sem autorização do Drive a rodada falha sem tocar no banco', () async {
    final db = createTestDatabase();
    final svc = SyncService(
      db,
      DriveAppData(fakeDrive({}, {}), () async => null),
      DriftPreferencesRepository(db),
    );
    expect(svc.run(), throwsStateError);
    await db.close();
  });
}
