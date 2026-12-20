import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/shared_preferences_provider.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final Ref _ref;
  static const String _key = 'theme_mode';

  ThemeNotifier(this._ref) : super(_loadThemeMode(_ref)) {
    // Initial load done
  }

  static ThemeMode _loadThemeMode(Ref ref) {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString(_key);
      if (raw == 'light') return ThemeMode.light;
      if (raw == 'dark') return ThemeMode.dark;
      return ThemeMode.system;
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = _ref.read(sharedPreferencesProvider);
    switch (mode) {
      case ThemeMode.light:
        await prefs.setString(_key, 'light');
        break;
      case ThemeMode.dark:
        await prefs.setString(_key, 'dark');
        break;
      case ThemeMode.system:
        await prefs.setString(_key, 'system');
        break;
    }
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier(ref);
});
