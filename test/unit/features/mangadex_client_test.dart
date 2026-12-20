import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/online/mangadex_client.dart';

String _manga() => jsonEncode({
  'result': 'ok',
  'data': [
    {
      'id': 'abc',
      'attributes': {
        'title': {'ja-ro': 'One Piece'},
        'description': {'en': 'Piratas.'},
        'status': 'ongoing',
        'year': 1997,
        'availableTranslatedLanguages': ['pt-br', 'en'],
      },
      'relationships': [
        {'type': 'author'},
        {
          'type': 'cover_art',
          'attributes': {'fileName': 'capa.jpg'},
        },
      ],
    },
  ],
});

void main() {
  emCartaz();
  test(
    'busca: monta o pedido, usa User-Agent próprio e lê capa e título',
    () async {
      late http.Request visto;
      final c = MangaDexClient(
        MockClient((r) async {
          visto = r;
          return http.Response(_manga(), 200);
        }),
        minInterval: Duration.zero,
      );
      final r = await c.search('one piece');
      expect(visto.headers['User-Agent'], MangaDexClient.userAgent);
      final q = visto.url.query;
      expect(q, contains('availableTranslatedLanguage%5B%5D=pt-br'));
      expect(q, contains('contentRating%5B%5D=safe'));
      expect(r.single.title, 'One Piece');
      expect(
        r.single.coverUrl,
        'https://uploads.mangadex.org/covers/abc/capa.jpg.256.jpg',
      );
      expect(r.single.pageUrl, 'https://mangadex.org/title/abc');
    },
  );

  test('capítulos: ignora externos e sem páginas', () async {
    Map<String, Object?> cap(String id, {String? ext, int pages = 10}) => {
      'id': id,
      'attributes': {
        'chapter': '1',
        'translatedLanguage': 'en',
        'externalUrl': ext,
        'pages': pages,
      },
    };
    final c = MangaDexClient(
      MockClient(
        (r) async => http.Response(
          jsonEncode({
            'data': [cap('a'), cap('b', ext: 'https://x'), cap('c', pages: 0)],
          }),
          200,
        ),
      ),
      minInterval: Duration.zero,
    );
    expect((await c.chapters('m')).map((e) => e.id), ['a']);
  });

  test('at-home: monta os endereços das páginas', () async {
    final c = MangaDexClient(
      MockClient(
        (r) async => http.Response(
          jsonEncode({
            'baseUrl': 'https://x.mangadex.network',
            'chapter': {
              'hash': 'h',
              'data': ['1.jpg', '2.jpg'],
            },
          }),
          200,
        ),
      ),
      minInterval: Duration.zero,
    );
    final a = await c.atHome('cap');
    expect(a.urls, [
      'https://x.mangadex.network/data/h/1.jpg',
      'https://x.mangadex.network/data/h/2.jpg',
    ]);
  });

  test(
    '429: espera e tenta de novo; depois de insistir, erro amigável',
    () async {
      var n = 0;
      final esperas = <Duration>[];
      final c = MangaDexClient(
        MockClient(
          (r) async => ++n < 3
              ? http.Response('', 429, headers: {'retry-after': '2'})
              : http.Response(_manga(), 200),
        ),
        minInterval: Duration.zero,
        wait: (d) async => esperas.add(d),
      );
      expect(await c.search('x'), hasLength(1));
      expect(esperas, contains(const Duration(seconds: 2)));

      final sempre = MangaDexClient(
        MockClient((r) async => http.Response('', 429)),
        minInterval: Duration.zero,
        wait: (_) async {},
      );
      await expectLater(
        sempre.search('x'),
        throwsA(
          isA<OnlineFailure>().having(
            (e) => e.rateLimited,
            'rateLimited',
            true,
          ),
        ),
      );
    },
  );

  test(
    'sem internet vira falha amigável; relatório só fora de mangadex.org',
    () async {
      final c = MangaDexClient(
        MockClient((r) async => throw Exception('offline')),
        minInterval: Duration.zero,
      );
      await expectLater(c.search('x'), throwsA(isA<OnlineFailure>()));

      var posts = 0;
      final r = MangaDexClient(
        MockClient((req) async {
          posts++;
          return http.Response('', 200);
        }),
      );
      await r.report(
        'https://uploads.mangadex.org/a.jpg',
        success: true,
        bytes: 1,
        millis: 1,
      );
      expect(posts, 0);
      await r.report(
        'https://abc.mangadex.network/data/h/1.jpg',
        success: true,
        bytes: 1,
        millis: 1,
      );
      expect(posts, 1);
    },
  );
}

void emCartaz() {
  test('em cartaz: pede obras em publicação, mais recentes primeiro', () async {
    late http.Request visto;
    final c = MangaDexClient(
      MockClient((r) async {
        visto = r;
        return http.Response(_manga(), 200);
      }),
      minInterval: Duration.zero,
    );
    final r = await c.nowPublishing();
    final q = visto.url.query;
    expect(q, contains('status%5B%5D=ongoing'));
    expect(q, contains('order%5BlatestUploadedChapter%5D=desc'));
    expect(q, contains('hasAvailableChapters=true'));
    expect(r.single.title, 'One Piece');
  });
}
