import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, green, dark }

class ThemeProvider extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _soundKey = 'sound_enabled';

  AppThemeMode _mode = AppThemeMode.green;
  bool _soundEnabled = true;

  AppThemeMode get mode => _mode;
  bool get soundEnabled => _soundEnabled;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeKey);
      _mode = AppThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeMode.green,
      );
      _soundEnabled = prefs.getBool(_soundKey) ?? true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setMode(AppThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.name);
    } catch (_) {}
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_soundKey, value);
    } catch (_) {}
  }
}
