import 'package:flutter/material.dart';
import 'package:terrasense/core/theme/app_palette.dart';

abstract final class AppTheme {
  static ThemeData light(AppPalette palette) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: palette.seed,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      );

  static ThemeData dark(AppPalette palette) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: palette.seed,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      );
}
