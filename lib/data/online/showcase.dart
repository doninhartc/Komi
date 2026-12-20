import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/failures.dart';

/// Item da vitrine "Em cartaz": só metadados públicos (capa, título, sinopse).
class ShowcaseItem {
  const ShowcaseItem({
    required this.id,
    required this.title,
    this.altTitle,
    this.coverUrl,
    this.synopsis,
    this.pageUrl,
    required this.provider,
  });

  final String id;
  final String title;
  final String? altTitle;
  final String? coverUrl;
  final String? synopsis;
  final String? pageUrl;

  /// De onde vêm os dados (atribuição).
  final String provider;
}

/// O que a fileira da vitrine mostra.
enum ShowcaseKind { emCartaz, populares, melhores, lancamentos, genero }

/// Pedido de uma fileira. `==` por valor, para servir de chave do provider.
class ShowcaseQuery {
  const ShowcaseQuery(this.kind, {this.genre, this.limit = 20});
  final ShowcaseKind kind;

  /// Quantas obras pedir.
  final int limit;

  /// Gênero em inglês, como o AniList usa ("Action", "Romance"…).
  final String? genre;

  @override
  bool operator ==(Object o) =>
      o is ShowcaseQuery &&
      o.kind == kind &&
      o.genre == genre &&
      o.limit == limit;

  @override
  int get hashCode => Object.hash(kind, genre, limit);
}

/// Fonte de metadados da vitrine. Hoje: AniList (mangás, manhwas). Para HQs
/// ocidentais há o [ComicVineShowcase], que só funciona com uma chave gratuita
/// do Comic Vine (o app não traz nenhuma e nada é cadastrado sem perguntar).
abstract interface class ShowcaseProvider {
  String get name;
  Future<List<ShowcaseItem>> fetch(ShowcaseQuery query, {int limit = 20});
}

/// AniList (GraphQL público, sem chave). Sem obras adultas.
class AniListShowcase implements ShowcaseProvider {
  AniListShowcase(this._http);
  final http.Client _http;

  @override
  String get name => 'AniList';

  static const _query = r'''
query($p:Int,$n:Int,$sort:[MediaSort],$status:MediaStatus,$genre:String,$minPop:Int){Page(page:$p,perPage:$n){media(type:MANGA,sort:$sort,status:$status,genre:$genre,popularity_greater:$minPop,isAdult:false){
id title{romaji english} coverImage{large} description(asHtml:false) siteUrl}}}''';

  static Map<String, Object?> _vars(ShowcaseQuery q, int limit) => {
    'p': 1,
    'n': limit,
    ...switch (q.kind) {
      ShowcaseKind.emCartaz => {
        'sort': ['TRENDING_DESC'],
        'status': 'RELEASING',
      },
      ShowcaseKind.populares => {
        'sort': ['POPULARITY_DESC'],
      },
      ShowcaseKind.melhores => {
        'sort': ['SCORE_DESC'],
        'minPop': 20000,
      },
      ShowcaseKind.lancamentos => {
        'sort': ['START_DATE_DESC'],
        'status': 'RELEASING',
        'minPop': 3000,
      },
      ShowcaseKind.genero => {
        'sort': ['POPULARITY_DESC'],
        'genre': q.genre,
      },
    },
  };

  @override
  Future<List<ShowcaseItem>> fetch(
    ShowcaseQuery query, {
    int limit = 20,
  }) async {
    final http.Response r;
    try {
      r = await _http.post(
        Uri.parse('https://graphql.anilist.co'),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'Komi/1.0 (leitor de quadrinhos)',
        },
        body: jsonEncode({'query': _query, 'variables': _vars(query, limit)}),
      );
    } catch (e) {
      throw OnlineFailure('Sem conexão com a vitrine.', cause: e);
    }
    if (r.statusCode == 429) {
      throw const OnlineFailure(
        'Muitos pedidos à vitrine. Tente de novo em instantes.',
        rateLimited: true,
      );
    }
    if (r.statusCode != 200)
      throw OnlineFailure('A vitrine respondeu com erro (${r.statusCode}).');
    final media =
        (((jsonDecode(utf8.decode(r.bodyBytes)) as Map)['data']
                    as Map?)?['Page']
                as Map?)?['media']
            as List?;
    return [
      for (final m in media ?? const [])
        ShowcaseItem(
          id: '${m['id']}',
          title:
              (m['title']['english'] ?? m['title']['romaji'] ?? '') as String,
          altTitle: m['title']['romaji'] as String?,
          coverUrl: (m['coverImage'] as Map?)?['large'] as String?,
          synopsis: _limpa(m['description'] as String?),
          pageUrl: m['siteUrl'] as String?,
          provider: name,
        ),
    ].where((i) => i.title.isNotEmpty).toList();
  }

  /// Sinopse sem marcações HTML (`<br>`, itálico…) e sem a linha de fonte.
  static String? _limpa(String? s) {
    if (s == null) return null;
    final t = s
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll(RegExp(r'\(Source:[^)]*\)'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return t.isEmpty ? null : t;
  }
}

/// HQs ocidentais via Comic Vine (https://comicvine.gamespot.com/api/). Pronto
/// para plugar, mas **desligado**: precisa de uma chave gratuita da própria
/// pessoa. Devolve volumes (séries) com capa e sinopse curta.
class ComicVineShowcase implements ShowcaseProvider {
  ComicVineShowcase(this._http, this.apiKey);
  final http.Client _http;
  final String apiKey;

  @override
  String get name => 'Comic Vine';

  @override
  Future<List<ShowcaseItem>> fetch(
    ShowcaseQuery query, {
    int limit = 20,
  }) async {
    final sort = switch (query.kind) {
      ShowcaseKind.lancamentos => 'start_year:desc',
      ShowcaseKind.emCartaz => 'date_last_updated:desc',
      _ => 'count_of_issues:desc',
    };
    final uri = Uri.https('comicvine.gamespot.com', '/api/volumes/', {
      'api_key': apiKey,
      'format': 'json',
      'sort': sort,
      'limit': '$limit',
      'field_list': 'id,name,image,deck,site_detail_url',
    });
    final http.Response r;
    try {
      r = await _http.get(
        uri,
        headers: {'User-Agent': 'Komi/1.0 (leitor de quadrinhos)'},
      );
    } catch (e) {
      throw OnlineFailure('Sem conexão com a vitrine.', cause: e);
    }
    if (r.statusCode != 200)
      throw OnlineFailure('O Comic Vine respondeu com erro (${r.statusCode}).');
    final results =
        (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['results'] as List? ??
        const [];
    return [
      for (final m in results)
        if (m['name'] != null)
          ShowcaseItem(
            id: '${m['id']}',
            title: m['name'] as String,
            coverUrl: (m['image'] as Map?)?['medium_url'] as String?,
            synopsis: m['deck'] as String?,
            pageUrl: m['site_detail_url'] as String?,
            provider: name,
          ),
    ];
  }
}
