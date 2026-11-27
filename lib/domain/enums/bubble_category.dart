/// Tipos de elementos textuais reconhecidos pelo Bubble Zoom (RF-013).
enum BubbleCategory {
  speech,
  thought,
  narration,
  caption,

  /// "Textos narrativos" do RF-013 (texto solto, fora de caixas).
  narrativeText,
  onomatopoeia;

  String get label => switch (this) {
    speech => 'Balões de fala',
    thought => 'Balões de pensamento',
    narration => 'Caixas de narração',
    caption => 'Legendas',
    narrativeText => 'Textos narrativos',
    onomatopoeia => 'Onomatopeias',
  };

  /// Categorias habilitadas por padrão na primeira execução.
  bool get enabledByDefault => this != onomatopoeia;
}
