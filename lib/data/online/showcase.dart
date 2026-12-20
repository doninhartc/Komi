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

/// Fonte de metadados da vitrine. Hoje: AniList (mangás). Para HQs, plugar
/// aqui um provedor do Comic Vine (precisa de chave gratuita) sem mexer na tela.
abstract interface class ShowcaseProvider {
  String get name;
  Future<List<ShowcaseItem>> nowPublishing({int limit = 20});
}

/// AniList (GraphQL público, sem chave). Só obras em publicação, sem adultas.
class AniListShowcase implements ShowcaseProvider {
  AniListShowcase(this._http);
  final http.Client _http;

  @override
  String get name => 'AniList';

  static const _query = r'''
query($p:Int,$n:Int){Page(page:$p,perPage:$n){media(type:MANGA,status:RELEASING,sort:TRENDING_DESC,isAdult:false){
id title{romaji english} coverImage{large} description(asHtml:false) siteUrl}}}''';

  @override
  Future<List<ShowcaseItem>> nowPublishing({int limit = 20}) async {
    final http.Response r;
    try {
      r = await _http.post(
        Uri.parse('https://graphql.anilist.co'),
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'Komi/1.0 (leitor de quadrinhos)',
        },
        body: jsonEncode({
          'query': _query,
          'variables': {'p': 1, 'n': limit},
        }),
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
