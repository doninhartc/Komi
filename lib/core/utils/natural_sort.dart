import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

/// Compara textos em ordem natural, sem diferenciar maiúsculas e minúsculas:
/// `pag2` < `pag10`, `Cap 9` < `cap 10`.
int naturalCompare(String a, String b) {
  final result = compareAsciiLowerCaseNatural(a, b);
  // Desempate estável para nomes que diferem apenas em caixa.
  return result != 0 ? result : a.compareTo(b);
}

/// Compara caminhos em ordem natural, segmento por segmento, para que
/// `vol2/01.jpg` venha antes de `vol10/01.jpg`.
int naturalPathCompare(String a, String b) {
  final sa = p.split(a.replaceAll('\\', '/'));
  final sb = p.split(b.replaceAll('\\', '/'));
  for (var i = 0; i < sa.length && i < sb.length; i++) {
    final c = naturalCompare(sa[i], sb[i]);
    if (c != 0) return c;
  }
  return sa.length.compareTo(sb.length);
}

extension NaturalSortX on List<String> {
  /// Ordena a lista in-place por ordem natural de caminho.
  void sortNatural() => sort(naturalPathCompare);
}
