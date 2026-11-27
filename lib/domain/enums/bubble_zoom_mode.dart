/// Modo do Bubble Zoom (RF-014).
enum BubbleZoomMode {
  auto,
  manual;

  String get label => switch (this) {
    auto => 'Automático',
    manual => 'Manual',
  };
}
