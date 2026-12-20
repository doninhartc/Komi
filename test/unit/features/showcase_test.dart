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
    final l = await p.fetch(const ShowcaseQuery(ShowcaseKind.emCartaz));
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
          .fetch(const ShowcaseQuery(ShowcaseKind.emCartaz)),
      throwsA(isA<OnlineFailure>()),
    );
    await expectLater(
      AniListShowcase(MockClient((r) async => http.Response('', 429)))
          .fetch(const ShowcaseQuery(ShowcaseKind.emCartaz)),
      throwsA(
        isA<OnlineFailure>().having((e) => e.rateLimited, 'rateLimited', true),
      ),
    );
  });

  test('fileiras: ordenações e gênero vão nas variáveis da consulta', () async {
    final corpos = <Map<String, dynamic>>[];
    final p = AniListShowcase(
      MockClient((r) async {
        corpos.add(jsonDecode(r.body) as Map<String, dynamic>);
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {'media': []},
            },
          }),
          200,
        );
      }),
    );
    await p.fetch(const ShowcaseQuery(ShowcaseKind.populares));
    await p.fetch(const ShowcaseQuery(ShowcaseKind.melhores));
    await p.fetch(const ShowcaseQuery(ShowcaseKind.genero, genre: 'Romance'));
    expect(corpos[0]['variables']['sort'], ['POPULARITY_DESC']);
    expect(corpos[1]['variables']['sort'], ['SCORE_DESC']);
    expect(corpos[2]['variables']['genre'], 'Romance');
    expect(
      const ShowcaseQuery(ShowcaseKind.genero, genre: 'Romance'),
      const ShowcaseQuery(ShowcaseKind.genero, genre: 'Romance'),
    );
  });

  test('Comic Vine (pronto, sem chave no app): lê volumes', () async {
    late Uri visto;
    final cv = ComicVineShowcase(
      MockClient((r) async {
        visto = r.url;
        return http.Response(
          jsonEncode({
            'results': [
              {
                'id': 7,
                'name': 'Saga',
                'image': {'medium_url': 'https://cv/x.jpg'},
                'deck': 'Epopeia.',
                'site_detail_url': 'https://cv/saga',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      'CHAVE',
    );
    final l = await cv.fetch(const ShowcaseQuery(ShowcaseKind.populares));
    expect(visto.queryParameters['api_key'], 'CHAVE');
    expect(l.single.title, 'Saga');
    expect(l.single.provider, 'Comic Vine');
  });
}
