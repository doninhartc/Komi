import 'dart:convert';

/// Idioma de uma fonte salva.
enum WebLanguage {
  ptBr('PT-BR'),
  en('EN');

  const WebLanguage(this.label);
  final String label;

  static WebLanguage parse(String? s) => WebLanguage.values.firstWhere(
    (l) => l.label == s,
    orElse: () => WebLanguage.ptBr,
  );
}

/// Site cadastrado pelo próprio usuário (o Komi não traz nenhum). A busca é
/// feita abrindo [searchUrlTemplate] na WebView, substituindo `{query}`.
class WebSource {
  const WebSource({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.searchUrlTemplate,
    this.language = WebLanguage.ptBr,
    this.favorite = false,
    this.confirmed = true,
  });

  final String id;
  final String name;
  final String baseUrl;
  final String searchUrlTemplate;
  final WebLanguage language;
  final bool favorite;

  /// Falso quando o endereço de busca é um palpite (`?s=`) que o app não
  /// conseguiu confirmar no site: a busca pode não achar nada.
  final bool confirmed;

  WebSource copyWith({
    String? name,
    String? baseUrl,
    String? searchUrlTemplate,
    WebLanguage? language,
    bool? favorite,
    bool? confirmed,
  }) => WebSource(
    id: id,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    searchUrlTemplate: searchUrlTemplate ?? this.searchUrlTemplate,
    language: language ?? this.language,
    favorite: favorite ?? this.favorite,
    confirmed: confirmed ?? this.confirmed,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'baseUrl': baseUrl,
    'search': searchUrlTemplate,
    'lang': language.label,
    'fav': favorite,
    'ok': confirmed,
  };

  factory WebSource.fromJson(Map<String, Object?> j) => WebSource(
    id: j['id']! as String,
    name: j['name']! as String,
    baseUrl: j['baseUrl']! as String,
    searchUrlTemplate: j['search']! as String,
    language: WebLanguage.parse(j['lang'] as String?),
    favorite: j['fav'] == true,
    confirmed: j['ok'] != false,
  );

  /// Endereço de busca para [query], com o texto codificado para URL.
  Uri searchUri(String query) => Uri.parse(
    searchUrlTemplate.replaceAll('{query}', Uri.encodeComponent(query)),
  );
}

/// Última página aberta na WebView, para voltar exatamente ao mesmo ponto.
class WebReadingHistory {
  const WebReadingHistory({
    required this.title,
    required this.currentUrl,
    required this.domain,
    required this.language,
    required this.lastAccess,
    this.saved = false,
  });

  final String title;
  final String currentUrl;
  final String domain;
  final WebLanguage language;
  final DateTime lastAccess;

  /// Página marcada com a estrela ("salvar/favoritar página").
  final bool saved;

  WebReadingHistory copyWith({
    String? title,
    String? currentUrl,
    DateTime? lastAccess,
    bool? saved,
  }) => WebReadingHistory(
    title: title ?? this.title,
    currentUrl: currentUrl ?? this.currentUrl,
    domain: domain,
    language: language,
    lastAccess: lastAccess ?? this.lastAccess,
    saved: saved ?? this.saved,
  );

  Map<String, Object?> toJson() => {
    'title': title,
    'url': currentUrl,
    'domain': domain,
    'lang': language.label,
    'at': lastAccess.toUtc().toIso8601String(),
    'saved': saved,
  };

  factory WebReadingHistory.fromJson(Map<String, Object?> j) =>
      WebReadingHistory(
        title: j['title']! as String,
        currentUrl: j['url']! as String,
        domain: j['domain']! as String,
        language: WebLanguage.parse(j['lang'] as String?),
        lastAccess: DateTime.parse(j['at']! as String),
        saved: j['saved'] == true,
      );
}

String encodeList(List<Map<String, Object?>> items) => jsonEncode(items);

List<Map<String, Object?>> decodeList(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    return [
      for (final e in jsonDecode(raw) as List)
        Map<String, Object?>.from(e as Map),
    ];
  } catch (_) {
    return const []; // dado corrompido: começa vazio em vez de travar
  }
}

/// Mensagem de erro (em português) se o cadastro da fonte for inválido; nulo
/// se estiver tudo certo. Só aceita HTTPS, e a busca precisa de `{query}`.
String? validateSource({
  required String name,
  required String baseUrl,
  required String template,
}) {
  if (name.trim().isEmpty) return 'Dê um nome para a fonte.';
  final base = Uri.tryParse(baseUrl.trim());
  if (base == null || base.scheme != 'https' || base.host.isEmpty) {
    return 'O endereço do site precisa começar com https://';
  }
  if (!template.contains('{query}')) {
    return 'O endereço de busca precisa ter {query} no lugar do texto buscado.';
  }
  final t = Uri.tryParse(template.replaceAll('{query}', 'teste'));
  if (t == null || t.scheme != 'https' || t.host.isEmpty) {
    return 'O endereço de busca precisa começar com https://';
  }
  return null;
}

/// Prioridade para listar fontes numa busca: PT-BR antes de EN, favoritas
/// primeiro dentro de cada idioma, depois por nome.
List<WebSource> sortSourcesForSearch(Iterable<WebSource> sources) =>
    [...sources]..sort((a, b) {
      final l = a.language.index.compareTo(b.language.index);
      if (l != 0) return l;
      if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

/// Domínio "principal" (últimos dois trechos; três para sufixos como
/// `.com.br`) usado para decidir se uma navegação continua no mesmo site.
String siteOf(String host) {
  final parts = host
      .toLowerCase()
      .split('.')
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.length <= 2) return parts.join('.');
  final comSufixo =
      parts.length >= 3 &&
      parts[parts.length - 2].length <= 3 &&
      parts.last.length == 2;
  return parts.sublist(parts.length - (comSufixo ? 3 : 2)).join('.');
}

/// Decisão da proteção de navegação da WebView.
enum NavDecision { allow, blockExternal, blockScheme }

/// [siteHost] é o domínio da página/fonte de origem. Só http/https passam;
/// outro domínio é bloqueado (pop-ups e redirecionamentos indesejados).
NavDecision decideNavigation(String url, {required String siteHost}) {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    return uri?.scheme == 'about' ? NavDecision.allow : NavDecision.blockScheme;
  }
  return siteOf(uri.host) == siteOf(siteHost)
      ? NavDecision.allow
      : NavDecision.blockExternal;
}

enum BackAction { pageHistory, close }

/// O que o botão voltar faz na WebView: volta na página se houver histórico;
/// senão, fecha a WebView.
BackAction decideBack({required bool canGoBack}) =>
    canGoBack ? BackAction.pageHistory : BackAction.close;
