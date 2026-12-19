import 'package:flutter/material.dart';

/// Paleta do Komi. A identidade visual definitiva ainda está em aberto
/// (seção 21); estes valores são provisórios e centralizados aqui.
abstract final class KomiColors {
  /// Cor-semente do esquema Material 3.
  static const seed = Color(0xFF7C4DFF);

  /// Fundo escuro estilo streaming.
  static const darkBackground = Color(0xFF0F0F0F);

  /// Fundo do leitor: preto puro para não competir com as páginas.
  static const readerBackground = Color(0xFF000000);

  /// Controles sobrepostos ao leitor.
  static const readerOverlay = Color(0xE6121212);
  static const readerOnOverlay = Color(0xFFF2F2F2);
}
