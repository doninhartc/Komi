import 'package:flutter/material.dart';

/// Ajustes tipográficos sobre o padrão Material 3 (fonte do sistema, para
/// funcionar offline sem baixar fontes).
TextTheme komiTextTheme(TextTheme base) => base.copyWith(
  titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
  titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
);
