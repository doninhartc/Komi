/// Direção de leitura (RF-007). Armazenada como texto: `ltr` / `rtl`.
enum ReadingDirection {
  /// Esquerda para a direita (quadrinhos ocidentais, manhwas).
  ltr,

  /// Direita para a esquerda (mangás).
  rtl;

  String get label => switch (this) {
    ltr => 'Esquerda → direita',
    rtl => 'Direita → esquerda',
  };
}
