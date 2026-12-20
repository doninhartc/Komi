import '../../domain/web/web_models.dart';

/// Sugestão do catálogo embutido: só sites **oficiais ou legais** (editoras,
/// plataformas e acervos abertos). O app não faz varredura da web e não sugere
/// sites piratas; a pessoa continua podendo colar qualquer link manualmente.
class SourceSuggestion {
  const SourceSuggestion({
    required this.name,
    required this.baseUrl,
    required this.searchUrlTemplate,
    required this.language,
    required this.about,
  });

  final String name;
  final String baseUrl;
  final String searchUrlTemplate;
  final WebLanguage language;
  final String about;

  WebSource toSource() => WebSource(
    id: 'sug-${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}',
    name: name,
    baseUrl: baseUrl,
    searchUrlTemplate: searchUrlTemplate,
    language: language,
  );
}

const sourceSuggestions = <SourceSuggestion>[
  SourceSuggestion(
    name: 'MangaDex',
    baseUrl: 'https://mangadex.org',
    searchUrlTemplate: 'https://mangadex.org/search?q={query}',
    language: WebLanguage.ptBr,
    about: 'Leitura de mangás e quadrinhos publicados por fãs e autores, com português.',
  ),
  SourceSuggestion(
    name: 'MANGA Plus',
    baseUrl: 'https://mangaplus.shueisha.co.jp',
    searchUrlTemplate:
        'https://mangaplus.shueisha.co.jp/search_result?keyword={query}',
    language: WebLanguage.en,
    about: 'Site oficial da Shueisha: capítulos grátis de One Piece, Jujutsu Kaisen e outros.',
  ),
  SourceSuggestion(
    name: 'Webtoon',
    baseUrl: 'https://www.webtoons.com',
    searchUrlTemplate: 'https://www.webtoons.com/en/search?keyword={query}',
    language: WebLanguage.en,
    about: 'Plataforma oficial de webtoons, grátis para ler.',
  ),
  SourceSuggestion(
    name: 'Tapas',
    baseUrl: 'https://tapas.io',
    searchUrlTemplate: 'https://tapas.io/search?q={query}&t=COMICS',
    language: WebLanguage.en,
    about: 'Plataforma oficial de quadrinhos e webcomics de autores independentes.',
  ),
  SourceSuggestion(
    name: 'VIZ',
    baseUrl: 'https://www.viz.com',
    searchUrlTemplate: 'https://www.viz.com/search?search={query}',
    language: WebLanguage.en,
    about: 'Editora oficial de mangás, com capítulos grátis.',
  ),
  SourceSuggestion(
    name: 'Internet Archive',
    baseUrl: 'https://archive.org',
    searchUrlTemplate: 'https://archive.org/search?query={query}',
    language: WebLanguage.en,
    about:
        'Acervo aberto: quadrinhos em domínio público e livros digitalizados.',
  ),
  SourceSuggestion(
    name: 'Comic Vine',
    baseUrl: 'https://comicvine.gamespot.com',
    searchUrlTemplate: 'https://comicvine.gamespot.com/search/?q={query}',
    language: WebLanguage.en,
    about: 'Enciclopédia de HQs ocidentais (informações, não leitura).',
  ),
];

/// Sugestões que a pessoa ainda não adicionou (compara pelo domínio).
List<SourceSuggestion> pendingSuggestions(Iterable<WebSource> saved) {
  final domains = {
    for (final s in saved) siteOf(Uri.tryParse(s.baseUrl)?.host ?? ''),
  };
  return [
    for (final s in sourceSuggestions)
      if (!domains.contains(siteOf(Uri.parse(s.baseUrl).host))) s,
  ];
}
