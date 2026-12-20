import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// Endereço do site (só https) a partir do que a pessoa digitou: aceita
/// "exemplo.com", "www.exemplo.com/pagina" ou "https://exemplo.com". Devolve
/// só a origem (esquema + domínio). Lança [FormatException] se não der.
Uri normalizeSiteUrl(String input) {
  var t = input.trim();
  if (t.isEmpty) throw const FormatException('Digite o endereço do site.');
  t = t.replaceFirst(RegExp(r'^http://', caseSensitive: false), 'https://');
  if (!t.toLowerCase().startsWith('https://')) t = 'https://$t';
  final u = Uri.tryParse(t);
  if (u == null || u.host.isEmpty || !u.host.contains('.')) {
    throw const FormatException(
      'Esse endereço não parece um site. Exemplo: exemplo.com',
    );
  }
  return Uri(
    scheme: 'https',
    host: u.host.toLowerCase(),
    port: u.hasPort ? u.port : null,
  );
}

/// Nome sugerido: o domínio sem "www." e sem a terminação ("exemplo.com.br" → "Exemplo").
String nameFromHost(String host) {
  final parts = host
      .toLowerCase()
      .replaceFirst(RegExp(r'^www\d*\.'), '')
      .split('.');
  final nome = parts.length > 1 ? parts.first : host;
  return nome.isEmpty ? host : nome[0].toUpperCase() + nome.substring(1);
}

final _tag = RegExp(r'<link\b[^>]*>', caseSensitive: false);

String? _attr(String tag, String name) {
  final m = RegExp(
    '$name\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s>]+))',
    caseSensitive: false,
  ).firstMatch(tag);
  return m == null ? null : (m.group(1) ?? m.group(2) ?? m.group(3));
}

/// `<link rel="search" type="application/opensearchdescription+xml" href=...>`
Uri? openSearchHref(String html, Uri base) {
  for (final m in _tag.allMatches(html)) {
    final tag = m.group(0)!;
    final rel = _attr(tag, 'rel')?.toLowerCase();
    final type = _attr(tag, 'type')?.toLowerCase() ?? '';
    final href = _attr(tag, 'href');
    if (rel == 'search' && type.contains('opensearch') && href != null) {
      return base.resolve(href);
    }
  }
  return null;
}

/// Modelo de busca do arquivo OpenSearch (`{searchTerms}` vira `{query}`).
String? templateFromOpenSearch(String xmlText, Uri base) {
  try {
    final doc = XmlDocument.parse(xmlText);
    for (final u in doc.findAllElements('Url')) {
      final type = u.getAttribute('type') ?? '';
      final template = u.getAttribute('template');
      if (template == null || !type.contains('html')) continue;
      final t = template
          .replaceAll('{searchTerms}', '{query}')
          .replaceAll(RegExp(r'\{[A-Za-z:]+\?\}'), '')
          .replaceAll(RegExp(r'[&?][A-Za-z_]+=(?=&|$)'), '');
      final abs = base
          .resolve(t.replaceAll('{query}', '__Q__'))
          .toString()
          .replaceAll('__Q__', '{query}');
      if (abs.contains('{query}') && abs.startsWith('https://')) return abs;
    }
  } catch (_) {}
  return null;
}

/// Formulário de busca da página inicial (método GET, campo de texto de busca).
String? templateFromForm(String html, Uri base) {
  for (final f in RegExp(
    r'<form\b[^>]*>.*?</form>',
    caseSensitive: false,
    dotAll: true,
  ).allMatches(html)) {
    final form = f.group(0)!;
    final open = RegExp(
      r'<form\b[^>]*>',
      caseSensitive: false,
    ).firstMatch(form)!.group(0)!;
    final method = (_attr(open, 'method') ?? 'get').toLowerCase();
    if (method != 'get') continue;
    final role = (_attr(open, 'role') ?? '').toLowerCase();
    String? campo;
    for (final i in RegExp(
      r'<input\b[^>]*>',
      caseSensitive: false,
    ).allMatches(form)) {
      final tag = i.group(0)!;
      final type = (_attr(tag, 'type') ?? 'text').toLowerCase();
      final name = _attr(tag, 'name');
      if (name == null || (type != 'text' && type != 'search')) continue;
      if (RegExp(
            r'^(s|q|search|query|keyword|keywords|term|busca|pesquisa)$',
            caseSensitive: false,
          ).hasMatch(name) ||
          type == 'search' ||
          role == 'search') {
        campo = name;
        break;
      }
    }
    if (campo == null) continue;
    final action = base.resolve(_attr(open, 'action') ?? '/');
    if (action.scheme != 'https') continue;
    final extra = <String, String>{
      for (final i in RegExp(
        r'<input\b[^>]*>',
        caseSensitive: false,
      ).allMatches(form))
        if ((_attr(i.group(0)!, 'type') ?? '').toLowerCase() == 'hidden' &&
            _attr(i.group(0)!, 'name') != null)
          _attr(i.group(0)!, 'name')!: _attr(i.group(0)!, 'value') ?? '',
    };
    final q = [
      '${Uri.encodeQueryComponent(campo)}={query}',
      for (final e in extra.entries)
        '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
    ].join('&');
    final sep = action.hasQuery ? '&' : '?';
    return '${action.toString()}$sep$q';
  }
  return null;
}

class DiscoveryResult {
  const DiscoveryResult(
    this.base,
    this.name,
    this.template, {
    required this.confirmed,
  });
  final Uri base;
  final String name;

  /// Modelo de busca com `{query}`.
  final String template;

  /// Falso quando o modelo é o padrão `?s={query}` (não confirmado pelo site).
  final bool confirmed;
}

/// Descobre o endereço de busca de um site: OpenSearch → formulário da página
/// inicial → padrão `?s=`. Lê só a página inicial e nunca o conteúdo das obras.
class SearchDiscovery {
  SearchDiscovery(this._http);
  final http.Client _http;

  static const _headers = {'User-Agent': 'Komi/1.0 (leitor de quadrinhos)'};
  static const _timeout = Duration(seconds: 8);

  Future<String?> _get(Uri u) async {
    try {
      final r = await _http.get(u, headers: _headers).timeout(_timeout);
      if (r.statusCode != 200) return null;
      final bytes = r.bodyBytes.length > 600000
          ? r.bodyBytes.sublist(0, 600000)
          : r.bodyBytes;
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  Future<DiscoveryResult> discover(Uri base) async {
    final nome = nameFromHost(base.host);
    final padrao = '${base.origin}/?s={query}';
    final home = await _get(base);
    if (home != null) {
      final os = openSearchHref(home, base);
      if (os != null && os.scheme == 'https') {
        final x = await _get(os);
        final t = x == null ? null : templateFromOpenSearch(x, base);
        if (t != null) return DiscoveryResult(base, nome, t, confirmed: true);
      }
      final f = templateFromForm(home, base);
      if (f != null) return DiscoveryResult(base, nome, f, confirmed: true);
    }
    return DiscoveryResult(base, nome, padrao, confirmed: false);
  }
}
