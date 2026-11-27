/// Ajuste da imagem na tela (RF-008).
enum FitMode {
  page,
  width,
  height,
  original;

  String get label => switch (this) {
    page => 'Página inteira',
    width => 'Largura',
    height => 'Altura',
    original => 'Tamanho original (1:1)',
  };
}
