import 'package:flutter/material.dart';

import 'colors.dart';
import 'typography.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = dark
        ? const ColorScheme.dark(
            primary: KomiColors.blueLight,
            onPrimary: Color(0xFF05142B),
            primaryContainer: KomiColors.blue,
            onPrimaryContainer: Colors.white,
            secondary: KomiColors.cyan,
            onSecondary: Color(0xFF00222A),
            secondaryContainer: Color(0xFF0F4A55),
            onSecondaryContainer: Color(0xFFD5F6FB),
            tertiary: KomiColors.yellow,
            onTertiary: Color(0xFF231B00),
            tertiaryContainer: Color(0xFF5C4B00),
            onTertiaryContainer: Color(0xFFFFEFA8),
            error: KomiColors.redText,
            onError: Color(0xFF2A0603),
            errorContainer: Color(0xFF5A1410),
            onErrorContainer: Color(0xFFFFDAD6),
            surface: KomiColors.darkBackground,
            onSurface: KomiColors.onDark,
            onSurfaceVariant: Color(0xFFC4C4D0),
            surfaceContainerLowest: KomiColors.darkBackground,
            surfaceContainerLow: KomiColors.surface1,
            surfaceContainer: KomiColors.surface1,
            surfaceContainerHigh: KomiColors.surface2,
            surfaceContainerHighest: Color(0xFF2C2C37),
            outline: Color(0xFF8A8A99),
            outlineVariant: Color(0xFF3A3A46),
          )
        : ColorScheme.fromSeed(seedColor: KomiColors.seed);
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
      textTheme: komiTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        color: dark ? KomiColors.surface1 : null,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? KomiColors.surface2 : null,
        indicatorColor: dark ? KomiColors.blue : null,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
      ),
    );
  }
}
