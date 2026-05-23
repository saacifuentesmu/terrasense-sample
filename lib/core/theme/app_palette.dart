import 'package:flutter/material.dart';

/// Available color palettes. Each is just a seed color —
/// Material 3 generates the full scheme from it.
enum AppPalette {
  terra(Color(0xFF795548), 'Terra'),
  beige(Color(0xFFBC8F6F), 'Beige'),
  forest(Color(0xFF2E7D32), 'Forest'),
  mushroom(Color(0xFFC8A951), 'Mushroom'),
  ocean(Color(0xFF37474F), 'Ocean'),
  sunset(Color(0xFFBF360C), 'Sunset');

  const AppPalette(this.seed, this.label);

  final Color seed;

  /// Display label (not localized — palette names are proper nouns).
  final String label;
}
