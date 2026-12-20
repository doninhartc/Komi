import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/core/errors/failures.dart';
import 'package:komi/data/online/showcase.dart';

void main() {
  test('AniList: lê título, capa e limpa a sinopse', () async {
    late http.Request visto;
    final p = AniListShowcase(
      MockClient((r) async {
        visto = r;
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'media': [
                  {
                    'id': 1,
                    'title': {'romaji': 'Temppal', 'english': 'Overgeared'},
                    'coverImage': {'large': 'https://s4.anilist.co/c.jpg'},
                    'description':
                        'Um ferreiro.<br><br>(Source: Tapas, edited)',
                    'siteUrl': 'https://anilist.co/manga/1',
                  },
                  {
                    'id': 2,
                    'title': {'romaji': 'Sem inglês'},
                    'coverImage': null,
                    'description': null,
                    'siteUrl': null,
                  },
                ],
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final l = await p.nowPublishing();
    expect(visto.url.host, 'graphql.anilist.co');
    expect(jsonDecode(visto.body)['query'], contains('isAdult:false'));
    expect(l.first.title, 'Overgeared');
    expect(l.first.altTitle, 'Temppal');
    expect(l.first.synopsis, 'Um ferreiro.');
    expect(l.first.provider, 'AniList');
    expect(l.last.title, 'Sem inglês'); // cai para o romaji
    expect(l.last.coverUrl, isNull);
  });

  test('erros viram falha amigável', () async {
    await expectLater(
      AniListShowcase(MockClient((r) async => throw Exception('off')))
          .nowPublishing(),
      throwsA(isA<OnlineFailure>()),
    );
    await expectLater(
      AniListShowcase(MockClient((r) async => http.Response('', 429)))
          .nowPublishing(),
      throwsA(
        isA<OnlineFailure>().having((e) => e.rateLimited, 'rateLimited', true),
      ),
    );
  });
}
