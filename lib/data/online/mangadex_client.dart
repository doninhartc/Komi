import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/failures.dart';
export '../../core/errors/failures.dart' show OnlineFailure;

/// Obra do catálogo MangaDex.
class OnlineManga {
  const OnlineManga({
    required this.id,
    required this.title,
    this.description,
    this.coverUrl,
    this.status,
    this.year,
    this.languages = const [],
  });

  final String id;
  final String title;
  final String? description;
  final String? coverUrl;
  final String? status;
  final int? year;
  final List<String> languages;

  /// Página da obra no MangaDex (atribuição e link de origem).
  String get pageUrl => 'https://mangadex.org/title/$id';
}

/// Categoria (tag) da própria API do MangaDex.
class MangaTag {
  const MangaTag(this.id, this.name, this.group);
  final String id;
  final String name;

  /// `genre`, `theme`, `format` ou `content`.
  final String group;
}

/// Capítulo disponível para leitura (capítulos externos são excluídos).
class OnlineChapter {
  const OnlineChapter({
    required this.id,
    required this.language,
    this.number,
    this.volume,
    this.title,
    this.pages = 0,
  });

  final String id;
  final String language;
  final String? number;
  final String? volume;
  final String? title;
  final int pages;

  String get label {
    final n = number == null ? 'Capítulo único' : 'Capítulo $number';
    return (title == null || title!.isEmpty) ? n : '$n · $title';
  }
}

/// Endereços das páginas de um capítulo (valem por cerca de 15 minutos).
class AtHomeChapter {
  const AtHomeChapter(this.baseUrl, this.hash, this.files);
  final String baseUrl;
  final String hash;
  final List<String> files;

  List<String> get urls => [for (final f in files) '$baseUrl/data/$hash/$f'];
}

/// Cliente da API pública do MangaDex (https://api.mangadex.org/docs/).
///
/// Regras seguidas: User-Agent próprio e genérico (sem dados pessoais), no
/// máximo ~4 pedidos por segundo (o limite é ~5), espera quando recebe 429,
/// endereço das imagens vindo sempre de `/at-home/server` (nunca fixo), sem
/// capítulos externos, e relatório de cada imagem carregada do MD@Home.
class MangaDexClient {
  MangaDexClient(
    this._http, {
    this.minInterval = const Duration(milliseconds: 250),
    this.maxRetries = 2,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future.delayed;

  final http.Client _http;
  final Duration minInterval;
  final int maxRetries;
  final Future<void> Function(Duration) _wait;

  static const userAgent =
      'Komi/1.0 (leitor de quadrinhos; sem coleta de dados)';
  static const _api = 'https://api.mangadex.org';
  static const languages = ['pt-br', 'en'];
  static const headers = {'User-Agent': userAgent};

  // Fila simples: um pedido por vez, com intervalo mínimo entre eles.
  Future<void> _fila = Future.value();
  DateTime _ultimo = DateTime.fromMillisecondsSinceEpoch(0);

  Future<Map<String, dynamic>> _get(String path, Map<String, Object> query) {
    final completer = Completer<Map<String, dynamic>>();
    _fila = _fila.then((_) async {
      try {
        completer.complete(await _getComEspera(path, query));
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<Map<String, dynamic>> _getComEspera(
    String path,
    Map<String, Object> query,
  ) async {
    final uri = Uri.parse('$_api$path')
        .replace(queryParameters: null, query: _queryString(query));
    for (var tentativa = 0; ; tentativa++) {
      final espera = minInterval - DateTime.now().difference(_ultimo);
      if (!espera.isNegative && espera > Duration.zero) await _wait(espera);
      _ultimo = DateTime.now();
      final http.Response r;
      try {
        r = await _http.get(uri, headers: headers);
      } catch (e) {
        throw OnlineFailure('Sem conexão com o catálogo.', cause: e);
      }
      if (r.statusCode == 429) {
        if (tentativa >= maxRetries) {
          throw const OnlineFailure(
            'Muitos pedidos ao catálogo. Tente de novo em alguns segundos.',
            rateLimited: true,
          );
        }
        final seg = int.tryParse(r.headers['retry-after'] ?? '') ?? 3;
        await _wait(Duration(seconds: seg.clamp(1, 30)));
        continue;
      }
      if (r.statusCode >= 400) {
        throw OnlineFailure('O catálogo respondeu com erro (${r.statusCode}).');
      }
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    }
  }

  static String _queryString(Map<String, Object> q) => [
    for (final e in q.entries)
      if (e.value is List)
        for (final v in e.value as List)
          '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent('$v')}'
      else
        '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent('${e.value}')}',
  ].join('&');

  static String _pick(Map<dynamic, dynamic>? m) {
    if (m == null || m.isEmpty) return '';
    return (m['pt-br'] ?? m['en'] ?? m.values.first) as String;
  }

  OnlineManga _manga(Map<String, dynamic> m) {
    final a = m['attributes'] as Map<String, dynamic>;
    String? cover;
    for (final r in (m['relationships'] as List)) {
      if (r['type'] == 'cover_art' && r['attributes'] != null) {
        cover =
            'https://uploads.mangadex.org/covers/${m['id']}/${r['attributes']['fileName']}.256.jpg';
      }
    }
    final desc = _pick(a['description'] as Map?);
    return OnlineManga(
      id: m['id'] as String,
      title: _pick(a['title'] as Map?),
      description: desc.isEmpty ? null : desc,
      coverUrl: cover,
      status: a['status'] as String?,
      year: a['year'] as int?,
      languages: [
        for (final l
            in (a['availableTranslatedLanguages'] as List? ?? const []))
          '$l',
      ],
    );
  }

  /// Busca por título e/ou filtros da própria API (categoria, situação,
  /// público). Sem título, ordena pelas mais seguidas.
  Future<List<OnlineManga>> search(
    String title, {
    int offset = 0,
    int limit = 20,
    List<String> tagIds = const [],
    String? status,
    String? demographic,
  }) async {
    final d = await _get('/manga', {
      if (title.trim().isNotEmpty) 'title': title,
      'limit': limit,
      'offset': offset,
      'includes[]': ['cover_art'],
      'availableTranslatedLanguage[]': languages,
      'contentRating[]': ['safe', 'suggestive'],
      if (tagIds.isNotEmpty) 'includedTags[]': tagIds,
      if (status != null) 'status[]': [status],
      if (demographic != null) 'publicationDemographic[]': [demographic],
      if (title.trim().isNotEmpty)
        'order[relevance]': 'desc'
      else
        'order[followedCount]': 'desc',
    });
    return [
      for (final m in (d['data'] as List)) _manga(m as Map<String, dynamic>),
    ];
  }

  /// Lista oficial de categorias (gêneros, temas…) do MangaDex.
  Future<List<MangaTag>> tags() async {
    final d = await _get('/manga/tag', const {});
    return [
      for (final t in (d['data'] as List))
        MangaTag(
          t['id'] as String,
          _pick(t['attributes']['name'] as Map<dynamic, dynamic>?),
          t['attributes']['group'] as String? ?? '',
        ),
    ];
  }

  /// Destaques do catálogo: as obras mais seguidas, com capítulos em pt-BR ou inglês.
  Future<List<OnlineManga>> featured({int limit = 20}) async {
    final d = await _get('/manga', {
      'limit': limit,
      'includes[]': ['cover_art'],
      'availableTranslatedLanguage[]': languages,
      'contentRating[]': ['safe', 'suggestive'],
      'hasAvailableChapters': 'true',
      'order[followedCount]': 'desc',
    });
    return [
      for (final m in (d['data'] as List)) _manga(m as Map<String, dynamic>),
    ];
  }

  /// Capítulos em ordem crescente, nos idiomas pedidos, sem os externos.
  Future<List<OnlineChapter>> chapters(
    String mangaId, {
    List<String> langs = languages,
    int offset = 0,
    int limit = 100,
  }) async {
    final d = await _get('/manga/$mangaId/feed', {
      'translatedLanguage[]': langs,
      'order[volume]': 'asc',
      'order[chapter]': 'asc',
      'limit': limit,
      'offset': offset,
      'includeExternalUrl': 0,
      'contentRating[]': ['safe', 'suggestive'],
    });
    return [
      for (final c in (d['data'] as List))
        if ((c['attributes']['externalUrl'] == null) &&
            (c['attributes']['pages'] as int? ?? 0) > 0)
          OnlineChapter(
            id: c['id'] as String,
            language: c['attributes']['translatedLanguage'] as String,
            number: c['attributes']['chapter'] as String?,
            volume: c['attributes']['volume'] as String?,
            title: c['attributes']['title'] as String?,
            pages: c['attributes']['pages'] as int,
          ),
    ];
  }

  /// Endereços das páginas do capítulo. Cada leitura pede de novo: o
  /// endereço expira.
  Future<AtHomeChapter> atHome(String chapterId) async {
    final d = await _get('/at-home/server/$chapterId', const {});
    final c = d['chapter'] as Map<String, dynamic>;
    return AtHomeChapter(d['baseUrl'] as String, c['hash'] as String, [
      for (final f in (c['data'] as List)) '$f',
    ]);
  }

  /// Baixa uma página (com o User-Agent do Komi) e avisa a rede MD@Home se deu
  /// certo ou não. Lança [OnlineFailure] se não conseguir.
  Future<List<int>> fetchImage(String url) async {
    final inicio = DateTime.now();
    try {
      final r = await _http.get(Uri.parse(url), headers: headers);
      final ms = DateTime.now().difference(inicio).inMilliseconds;
      final ok = r.statusCode == 200;
      unawaited(
        report(
          url,
          success: ok,
          bytes: r.bodyBytes.length,
          millis: ms,
          cached: r.headers['x-cache']?.startsWith('HIT') ?? false,
        ),
      );
      if (!ok) throw OnlineFailure('A página não carregou (${r.statusCode}).');
      return r.bodyBytes;
    } on OnlineFailure {
      rethrow;
    } catch (e) {
      unawaited(
        report(
          url,
          success: false,
          bytes: 0,
          millis: DateTime.now().difference(inicio).inMilliseconds,
        ),
      );
      throw OnlineFailure('Sem conexão para carregar a página.', cause: e);
    }
  }

  /// Avisa a rede MD@Home se uma imagem carregou. Só para endereços fora de
  /// mangadex.org, como a documentação pede. Nunca derruba a leitura.
  Future<void> report(
    String url, {
    required bool success,
    required int bytes,
    required int millis,
    bool cached = false,
  }) async {
    if (Uri.parse(url).host.endsWith('mangadex.org')) return;
    try {
      await _http.post(
        Uri.parse('https://api.mangadex.network/report'),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode({
          'url': url,
          'success': success,
          'bytes': bytes,
          'duration': millis,
          'cached': cached,
        }),
      );
    } catch (_) {}
  }
}
