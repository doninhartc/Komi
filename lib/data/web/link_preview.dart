import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Prévia de um link, como a que apps de conversa mostram: título, descrição e
/// capa vindos das tags Open Graph da própria página.
class LinkPreview {
  const LinkPreview({
    required this.url,
    this.title,
    this.description,
    this.imageUrl,
  });
  final Uri url;
  final String? title;
  final String? description;
  final String? imageUrl;

  bool get isEmpty => (title ?? '').isEmpty;
}

/// Lê as tags `og:title`, `og:description` e `og:image` (com `<title>` e
/// `meta description` como reserva). Só lê metadados: nunca o conteúdo.
LinkPreview parsePreview(String body, Uri url) {
  final doc = html.parse(body);
  String? meta(String key) {
    for (final m in doc.querySelectorAll('meta')) {
      final k = m.attributes['property'] ?? m.attributes['name'];
      if (k == key) {
        final v = m.attributes['content']?.trim();
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  final title = meta('og:title') ?? doc.querySelector('title')?.text.trim();
  final img = meta('og:image') ?? meta('twitter:image');
  final resolved = img == null ? null : url.resolve(img).toString();
  return LinkPreview(
    url: url,
    title: (title == null || title.isEmpty) ? null : title,
    description: meta('og:description') ?? meta('description'),
    imageUrl: (resolved != null && resolved.startsWith('https://'))
        ? resolved
        : null,
  );
}

/// Busca a prévia com um `GET` simples (timeout curto, limite de tamanho).
/// Não tenta contornar bloqueios: se o site recusar, devolve nulo e o app
/// oferece ler da página aberta na WebView.
class LinkPreviewService {
  LinkPreviewService(this._http);
  final http.Client _http;

  static const _headers = {'User-Agent': 'Komi/1.0 (prévia de link)'};

  Future<LinkPreview?> fetch(Uri url) async {
    if (url.scheme != 'https') return null;
    try {
      final r = await _http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final bytes = r.bodyBytes.length > 600000
          ? r.bodyBytes.sublist(0, 600000)
          : r.bodyBytes;
      final p = parsePreview(utf8.decode(bytes, allowMalformed: true), url);
      return p.isEmpty ? null : p;
    } catch (_) {
      return null;
    }
  }

  /// Baixa só a capa (até 3 MB) para [dir]; devolve o caminho ou nulo.
  Future<String?> saveCover(String imageUrl, Directory dir) async {
    try {
      final u = Uri.parse(imageUrl);
      if (u.scheme != 'https') return null;
      final r = await _http
          .get(u, headers: _headers)
          .timeout(const Duration(seconds: 10));
      final type = r.headers['content-type'] ?? '';
      if (r.statusCode != 200 ||
          !type.startsWith('image/') ||
          r.bodyBytes.length > 3 * 1024 * 1024)
        return null;
      dir.createSync(recursive: true);
      final ext = type.contains('png')
          ? 'png'
          : (type.contains('webp') ? 'webp' : 'jpg');
      final f = File(
        p.join(dir.path, '${sha1.convert(utf8.encode(imageUrl))}.$ext'),
      );
      await f.writeAsBytes(r.bodyBytes);
      return f.path;
    } catch (_) {
      return null;
    }
  }
}
