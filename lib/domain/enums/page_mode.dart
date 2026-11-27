/// Modo de exibição de páginas (RF-007).
enum PageMode {
  single,
  double;

  String get label => switch (this) {
    single => 'Página única',
    PageMode.double => 'Página dupla',
  };
}
