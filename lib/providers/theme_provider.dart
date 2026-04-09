// providers/theme_provider.dart
//
// Supports: light / dark / system + custom seed color.
// Persists both ThemeMode and seed color via SharedPreferences.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  static const _keyMode  = 'theme_mode';
  static const _keyColor = 'theme_seed_color';

  ThemeMode _themeMode = ThemeMode.system;
  Color     _seedColor = AppTheme.defaultSeed;

  ThemeMode get themeMode  => _themeMode;
  Color     get seedColor  => _seedColor;

  bool get isLight  => _themeMode == ThemeMode.light;
  bool get isDark   => _themeMode == ThemeMode.dark;
  bool get isSystem => _themeMode == ThemeMode.system;

  ThemeData get lightTheme => AppTheme.buildLight(_seedColor);
  ThemeData get darkTheme  => AppTheme.buildDark(_seedColor);

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    // Restore mode
    final mode = prefs.getString(_keyMode) ?? 'system';
    _themeMode = mode == 'dark'
        ? ThemeMode.dark
        : mode == 'light'
            ? ThemeMode.light
            : ThemeMode.system;

    // Restore seed color
    final colorValue = prefs.getInt(_keyColor);
    if (colorValue != null) {
      _seedColor = Color(colorValue);
    }

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyMode,
      mode == ThemeMode.dark ? 'dark' : mode == ThemeMode.light ? 'light' : 'system',
    );
  }

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyColor, color.toARGB32());
  }

  /// Quick toggle: light ↔ dark (skips system).
  Future<void> toggle() async {
    await setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}
