import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrasense/core/theme/app_palette.dart';

const _paletteKey = 'colorPalette';

final paletteProvider =
    StateNotifierProvider<PaletteNotifier, AppPalette>((ref) {
  return PaletteNotifier();
});

class PaletteNotifier extends StateNotifier<AppPalette> {
  PaletteNotifier() : super(AppPalette.terra) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_paletteKey);
    if (name != null) {
      state = AppPalette.values.firstWhere(
        (p) => p.name == name,
        orElse: () => AppPalette.terra,
      );
    }
  }

  Future<void> select(AppPalette palette) async {
    state = palette;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, palette.name);
  }
}
