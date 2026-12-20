import 'package:flutter_test/flutter_test.dart';
import 'package:komi/data/repositories/drift_misc_repositories.dart';
import 'package:komi/data/web/source_suggestions.dart';
import 'package:komi/features/online/ui/web_shield.dart';
import 'package:komi/data/web/web_repository.dart';
import 'package:komi/domain/web/web_models.dart';

import '../database/test_database.dart';

void main() {
  test('link de busca: {query} codificado', () {
    const s = WebSource(
      id: '1',
      name: 'Meu site',
      baseUrl: 'https://exemplo.com',
      searchUrlTemplate: 'https://exemplo.com/?s={query}',
    );
    expect(
      s.searchUri('Berserk & Cia').toString(),
      'https://exemplo.com/?s=Berserk%20%26%20Cia',
    );
  });

  test('validação da fonte: https obrigatório e {query} na busca', () {
    expect(
      validateSource(
        name: '',
        baseUrl: 'https://a.com',
        template: 'https://a.com/?s={query}',
      ),
      isNotNull,
    );
    expect(
      validateSource(
        name: 'A',
        baseUrl: 'http://a.com',
        template: 'https://a.com/?s={query}',
      ),
      isNotNull,
    );
    expect(
      validateSource(
        name: 'A',
        baseUrl: 'https://a.com',
        template: 'https://a.com/?s=',
      ),
      contains('{query}'),
    );
    expect(
      validateSource(
        name: 'A',
        baseUrl: 'https://a.com',
        template: 'http://a.com/?s={query}',
      ),
      isNotNull,
    );
    expect(
      validateSource(
        name: 'A',
        baseUrl: 'https://a.com',
        template: 'https://a.com/?s={query}',
      ),
      isNull,
    );
  });

  test('fontes: PT-BR antes de EN, favoritas primeiro', () {
    WebSource s(String n, WebLanguage l, {bool fav = false}) => WebSource(
      id: n,
      name: n,
      baseUrl: 'https://x.com',
      searchUrlTemplate: 'https://x.com/{query}',
      language: l,
      favorite: fav,
    );
    final ordem = sortSourcesForSearch([
      s('B-en', WebLanguage.en, fav: true),
      s('C-pt', WebLanguage.ptBr),
      s('A-pt', WebLanguage.ptBr),
      s('D-pt-fav', WebLanguage.ptBr, fav: true),
    ]).map((e) => e.name);
    expect(ordem, ['D-pt-fav', 'A-pt', 'C-pt', 'B-en']);
  });

  test('proteção de navegação: mesmo site passa; outro domínio e esquemas estranhos são barrados', () {
    NavDecision d(String u) =>
        decideNavigation(u, siteHost: 'www.exemplo.com.br');
    expect(d('https://exemplo.com.br/capitulo-1'), NavDecision.allow);
    expect(d('https://leitor.exemplo.com.br/x'), NavDecision.allow);
    expect(d('https://propaganda.net/ad'), NavDecision.blockExternal);
    expect(d('intent://abrir#Intent;end'), NavDecision.blockScheme);
    expect(d('market://details?id=x'), NavDecision.blockScheme);
    expect(d('about:blank'), NavDecision.allow);
    expect(siteOf('www.exemplo.com.br'), 'exemplo.com.br');
    expect(siteOf('m.site.com'), 'site.com');
  });

  test('repositório: fontes e histórico (um ponto por domínio, páginas salvas à parte)', () async {
    final db = createTestDatabase();
    final repo = WebRepository(DriftPreferencesRepository(db));
    expect(await repo.sources(), isEmpty); // o app não traz nenhuma fonte

    const s = WebSource(
      id: '1',
      name: 'Meu site',
      baseUrl: 'https://exemplo.com',
      searchUrlTemplate: 'https://exemplo.com/?s={query}',
    );
    await repo.saveSource(s);
    await repo.saveSource(s.copyWith(name: 'Renomeado', favorite: true));
    expect((await repo.sources()).single.name, 'Renomeado');
    await repo.removeSource('1');
    expect(await repo.sources(), isEmpty);

    WebReadingHistory h(String url, int min, {bool saved = false}) =>
        WebReadingHistory(
          title: 'Cap $url',
          currentUrl: url,
          domain: 'exemplo.com',
          language: WebLanguage.ptBr,
          lastAccess: DateTime.utc(2026, 12, 20, 10, min),
          saved: saved,
        );
    await repo.record(h('https://exemplo.com/1', 1));
    await repo.record(
      h('https://exemplo.com/2', 2),
    ); // substitui a anterior do domínio
    expect((await repo.history()).map((e) => e.currentUrl), [
      'https://exemplo.com/2',
    ]);
    await repo.setSaved('https://exemplo.com/2', true);
    await repo.record(h('https://exemplo.com/3', 3)); // a salva fica
    expect((await repo.history()).map((e) => e.currentUrl), [
      'https://exemplo.com/3',
      'https://exemplo.com/2',
    ]);
    await db.close();
  });

  test('dado corrompido não derruba: lista vazia', () {
    expect(decodeList('isto não é json'), isEmpty);
    expect(decodeList(null), isEmpty);
  });

  test('catálogo de sugestões: só https, com {query}, e some o que já foi adicionado', () {
    for (final s in sourceSuggestions) {
      expect(s.baseUrl, startsWith('https://'));
      expect(
        validateSource(
          name: s.name,
          baseUrl: s.baseUrl,
          template: s.searchUrlTemplate,
        ),
        isNull,
        reason: s.name,
      );
    }
    final jaTem = [sourceSuggestions.first.toSource()];
    expect(
      pendingSuggestions(jaTem).map((e) => e.name),
      isNot(contains(sourceSuggestions.first.name)),
    );
    expect(pendingSuggestions(const []), hasLength(sourceSuggestions.length));
  });

  test('fonte não confirmada é guardada e lida de volta', () {
    const s = WebSource(
      id: '1',
      name: 'A',
      baseUrl: 'https://a.com',
      searchUrlTemplate: 'https://a.com/?s={query}',
      confirmed: false,
    );
    expect(WebSource.fromJson(s.toJson()).confirmed, isFalse);
  });

  test('voltar na WebView: histórico da página primeiro, depois fecha', () {
    expect(decideBack(canGoBack: true), BackAction.pageHistory);
    expect(decideBack(canGoBack: false), BackAction.close);
  });

  test('proteção: domínios de rastreio/propaganda e esquemas perigosos são barrados', () {
    expect(isBlockedTracker('ad.doubleclick.net'), isTrue);
    expect(isBlockedTracker('www.google-analytics.com'), isTrue);
    expect(isBlockedTracker('exemplo.com'), isFalse);
    expect(
      isBlockedTracker('notdoubleclick.net'),
      isFalse,
    ); // só o domínio e subdomínios
    expect(shieldScript(), contains('window.open'));
    expect(shieldScript(), contains("'doubleclick.net'"));
    for (final u in [
      'file:///sdcard/x.html',
      'content://x/y',
      'intent://a#Intent;end',
      'javascript:alert(1)',
    ]) {
      expect(
        decideNavigation(u, siteHost: 'exemplo.com'),
        NavDecision.blockScheme,
        reason: u,
      );
    }
  });
}
