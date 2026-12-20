import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/online/chapter_download.dart';
import 'package:komi/data/online/mangadex_client.dart';

void main() {
  test('monta um CBZ com as páginas do capítulo, em ordem', () async {
    final client = MangaDexClient(
      MockClient((r) async {
        if (r.url.path.startsWith('/at-home/server/')) {
          return http.Response(
            jsonEncode({
              'baseUrl': 'https://srv.example',
              'chapter': {
                'hash': 'h',
                'data': ['a.jpg', 'b.png'],
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (r.url.host == 'api.mangadex.network') {
          return http.Response('', 200);
        }
        return http.Response(r.url.path, 200);
      }),
      minInterval: Duration.zero,
    );
    final dir = Directory.systemTemp.createTempSync('cbz');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = await downloadChapterAsCbz(
      client,
      manga: const OnlineManga(id: 'm', title: 'Obra: x'),
      chapter: const OnlineChapter(id: 'c', language: 'en', number: '1'),
      destDir: dir,
    );
    expect(path.endsWith('Obra_ x - Capítulo 1 (en).cbz'), isTrue);
    final z = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
    expect(z.files.map((f) => f.name), ['0001.jpg', '0002.png']);
    expect(utf8.decode(z.files.first.content), '/data/h/a.jpg');
  });
}
