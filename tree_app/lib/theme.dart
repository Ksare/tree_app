import 'package:flutter/material.dart';
import 'providers/theme_provider.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        scaffoldBackgroundColor: const Color(0xFFF4FAF2),
        useMaterial3: true,
      );

  // soft dark-green tones
  static ThemeData get green => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
          surface: const Color(0xFF1E2A1E),
          onSurface: const Color(0xFFD6EAD6),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A2318),
        cardColor: const Color(0xFF243022),
        useMaterial3: true,
      );

  // pure dark
  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
          surface: const Color(0xFF1C1C1E),
          onSurface: const Color(0xFFEAEAEA),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
        useMaterial3: true,
      );

  static ThemeData forMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.green:
        return green;
      case AppThemeMode.dark:
        return dark;
      case AppThemeMode.light:
        return light;
    }
  }

  static Color cardBg(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.green:
        return const Color(0xFF2C3B29);
      case AppThemeMode.dark:
        return const Color(0xFF2A2A2A);
      case AppThemeMode.light:
        return const Color(0xFFEDE9E3);
    }
  }
}
