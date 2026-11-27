const _diacritics = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
  'ý': 'y',
  'ÿ': 'y',
};

extension StringSearchX on String {
  /// Normaliza o texto para pesquisa: minúsculas, sem acentos e com espaços
  /// colapsados. A pesquisa não diferencia maiúsculas e minúsculas (RF-001).
  String normalizedForSearch() {
    final lower = toLowerCase().trim();
    final buffer = StringBuffer();
    var lastWasSpace = false;
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      final isSpace = ch.trim().isEmpty;
      if (isSpace) {
        if (!lastWasSpace) buffer.write(' ');
        lastWasSpace = true;
        continue;
      }
      lastWasSpace = false;
      buffer.write(_diacritics[ch] ?? ch);
    }
    return buffer.toString();
  }

  /// Verdadeiro se este texto contém [query] após normalização.
  bool matchesSearch(String query) {
    final q = query.normalizedForSearch();
    return q.isEmpty || normalizedForSearch().contains(q);
  }
}
