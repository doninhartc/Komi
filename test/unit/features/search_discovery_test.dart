import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komi/data/web/search_discovery.dart';

void main() {
  test(
    'endereço: aceita sem https, sobe http para https e fica só com o domínio',
    () {
      expect(normalizeSiteUrl('exemplo.com').toString(), 'https://exemplo.com');
      expect(
        normalizeSiteUrl(' www.Exemplo.com.br/pagina?x=1 ').toString(),
        'https://www.exemplo.com.br',
      );
      expect(
        normalizeSiteUrl('http://exemplo.com/').toString(),
        'https://exemplo.com',
      );
      expect(() => normalizeSiteUrl(''), throwsFormatException);
      expect(() => normalizeSiteUrl('abc'), throwsFormatException);
      expect(nameFromHost('www.exemplo.com.br'), 'Exemplo');
      expect(nameFromHost('mangas.site.net'), 'Mangas');
    },
  );

  final base = Uri.parse('https://exemplo.com');

  test('OpenSearch: acha o link e o modelo de busca', () {
    const html =
        '<head><link rel="search" type="application/opensearchdescription+xml" title="Busca" href="/opensearch.xml"></head>';
    expect(
      openSearchHref(html, base).toString(),
      'https://exemplo.com/opensearch.xml',
    );
    const xml =
        '''<OpenSearchDescription xmlns="http://a9.com/-/spec/opensearch/1.1/">
      <Url type="application/rss+xml" template="https://exemplo.com/feed?q={searchTerms}"/>
      <Url type="text/html" template="/busca?titulo={searchTerms}&amp;pagina={startPage?}"/>
    </OpenSearchDescription>''';
    expect(
      templateFromOpenSearch(xml, base),
      'https://exemplo.com/busca?titulo={query}',
    );
  });

  test('formulário de busca: usa o campo e a ação (GET)', () {
    const html =
        '''<form role="search" method="get" action="https://exemplo.com/"><input type="text" name="s"><input type="hidden" name="post_type" value="manga"></form>''';
    expect(
      templateFromForm(html, base),
      'https://exemplo.com/?s={query}&post_type=manga',
    );
    expect(
      templateFromForm(
        '<form method="post" action="/x"><input name="q"></form>',
        base,
      ),
      isNull,
    );
    expect(
      templateFromForm(
        '<form action="/pesquisa"><input type="search" name="termo"></form>',
        base,
      ),
      'https://exemplo.com/pesquisa?termo={query}',
    );
  });

  test(
    'descoberta: OpenSearch, formulário e, se nada achar, o padrão ?s=',
    () async {
      final porOpenSearch = SearchDiscovery(
        MockClient((r) async {
          if (r.url.path == '/opensearch.xml') {
            return http.Response(
              '<OpenSearchDescription><Url type="text/html" template="https://exemplo.com/?q={searchTerms}"/></OpenSearchDescription>',
              200,
            );
          }
          return http.Response(
            '<link rel="search" type="application/opensearchdescription+xml" href="/opensearch.xml">',
            200,
          );
        }),
      );
      final a = await porOpenSearch.discover(base);
      expect(a.template, 'https://exemplo.com/?q={query}');
      expect(a.confirmed, isTrue);

      final porForm = SearchDiscovery(
        MockClient(
          (r) async => http.Response(
            '<form action="/"><input type="search" name="busca"></form>',
            200,
          ),
        ),
      );
      expect(
        (await porForm.discover(base)).template,
        'https://exemplo.com/?busca={query}',
      );

      final nada = SearchDiscovery(
        MockClient((r) async => http.Response('<html>nada</html>', 200)),
      );
      final n = await nada.discover(base);
      expect(n.template, 'https://exemplo.com/?s={query}');
      expect(n.confirmed, isFalse);
      expect(n.name, 'Exemplo');

      final offline = SearchDiscovery(
        MockClient((r) async => throw Exception('off')),
      );
      expect((await offline.discover(base)).confirmed, isFalse); // nunca lança
    },
  );
}
