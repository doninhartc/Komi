import '../enums/page_mode.dart';

/// Agrupa páginas em "telas" (spreads) conforme o modo de leitura (RF-007).
///
/// - Página única: cada página sozinha.
/// - Página dupla (RN-013): a primeira página isolada; depois pares
///   (2–3, 4–5…); a última fica isolada quando sobra.
///
/// Os índices começam em 0 e estão sempre em ordem de leitura; a ordem visual
/// (esquerda/direita) é decidida pela direção de leitura na interface.
List<List<int>> buildSpreads(int pageCount, PageMode mode) {
  if (pageCount <= 0) return const [];
  if (mode == PageMode.single || pageCount == 1) {
    return [
      for (var i = 0; i < pageCount; i++) [i],
    ];
  }
  final spreads = <List<int>>[
    [0],
  ];
  for (var i = 1; i < pageCount; i += 2) {
    spreads.add(i + 1 < pageCount ? [i, i + 1] : [i]);
  }
  return spreads;
}

/// Índice do spread que contém [page].
int spreadIndexOf(List<List<int>> spreads, int page) {
  for (var i = 0; i < spreads.length; i++) {
    if (spreads[i].contains(page)) return i;
  }
  return spreads.isEmpty ? 0 : (page < 0 ? 0 : spreads.length - 1);
}
