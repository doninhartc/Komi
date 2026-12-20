import 'package:flutter/material.dart';

/// Paleta do Komi, tirada do ícone pop-art: azul, amarelo, vermelho e ciano,
/// com contornos pretos, sobre fundo quase preto. O app é só escuro.
abstract final class KomiColors {
  /// Cor-semente (azul do ícone), usada só se o tema claro for ligado.
  static const seed = Color(0xFF2B6CB8);

  static const blue = Color(0xFF2B6CB8);
  static const blueLight = Color(0xFF4F8FE0); // texto e botões sobre o escuro
  static const yellow = Color(0xFFFDD72E); // selos, Top 10, foco
  static const red = Color(0xFFE63B2E); // progresso e alertas (preenchimentos)
  static const redText = Color(
    0xFFF2564A,
  ); // vermelho para texto (contraste AA)
  static const cyan = Color(0xFF2BB5C8); // secundária, chips

  /// Fundo e superfícies.
  static const darkBackground = Color(0xFF0E0E12);
  static const surface1 = Color(0xFF17171D);
  static const surface2 = Color(0xFF22222B);
  static const onDark = Color(0xFFF4F4F7);

  /// Fundo do leitor: preto puro para não competir com as páginas.
  static const readerBackground = Color(0xFF000000);

  /// Controles sobrepostos ao leitor.
  static const readerOverlay = Color(0xE6121212);
  static const readerOnOverlay = Color(0xFFF2F2F2);
}
