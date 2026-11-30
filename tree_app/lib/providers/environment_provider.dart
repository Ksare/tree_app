import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/season.dart';

class EnvironmentProvider extends ChangeNotifier {
  WeatherType _weather = WeatherType.sunny;
  bool _weatherLoaded = false;

  Season get season => SeasonInfo.current();
  TimePeriod get timePeriod => TimePeriodInfo.current();
  WeatherType get weather => _weather;
  bool get weatherLoaded => _weatherLoaded;

  /// Fetch real weather via IP geolocation + Open-Meteo.
  /// No permissions needed — uses public IP to get approximate city.
  Future<void> fetchWeather() async {
    try {
      // Step 1: get lat/lon from IP (no API key, free service)
      final locRes = await http
          .get(Uri.parse('https://ip-api.com/json/'))
          .timeout(const Duration(seconds: 6));
      if (locRes.statusCode != 200) return;
      final loc = jsonDecode(locRes.body) as Map<String, dynamic>;
      final lat = loc['lat'];
      final lon = loc['lon'];
      if (lat == null || lon == null) return;

      // Step 2: get current weather code from Open-Meteo (free, no API key)
      final weatherRes = await http
          .get(Uri.parse(
            'https://api.open-meteo.com/v1/forecast'
            '?latitude=$lat&longitude=$lon'
            '&current=weather_code,is_day'
            '&forecast_days=1',
          ))
          .timeout(const Duration(seconds: 6));
      if (weatherRes.statusCode != 200) return;
      final data = jsonDecode(weatherRes.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>;
      final code = (current['weather_code'] as num).toInt();

      _weather = _codeToWeather(code);
      _weatherLoaded = true;
      notifyListeners();
    } catch (_) {
      // Network unavailable — keep default (sunny)
    }
  }

  WeatherType _codeToWeather(int code) {
    if (code == 0) return WeatherType.sunny;
    if (code <= 3 || code == 45 || code == 48) return WeatherType.cloudy;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return WeatherType.snowy;
    }
    // drizzle, rain, showers, thunderstorm
    return WeatherType.rainy;
  }

  List<Color> get backgroundGradient {
    switch (timePeriod) {
      case TimePeriod.morning:
        return [const Color(0xFFFFE0B2), const Color(0xFFFFF8E1)];
      case TimePeriod.day:
        return [const Color(0xFFE8F5E9), const Color(0xFFF1F8E9)];
      case TimePeriod.evening:
        return [const Color(0xFFFFCCBC), const Color(0xFFFFE0B2)];
      case TimePeriod.night:
        return [const Color(0xFF1A237E), const Color(0xFF283593)];
    }
  }

  List<Color> backgroundGradientDark(bool isDarkTheme) {
    if (!isDarkTheme) return backgroundGradient;
    switch (timePeriod) {
      case TimePeriod.morning:
        return [const Color(0xFF1B2A1B), const Color(0xFF243024)];
      case TimePeriod.day:
        return [const Color(0xFF1A2318), const Color(0xFF1E2A1E)];
      case TimePeriod.evening:
        return [const Color(0xFF2A1A10), const Color(0xFF1E2318)];
      case TimePeriod.night:
        return [const Color(0xFF0D0D1A), const Color(0xFF121218)];
    }
  }
}
