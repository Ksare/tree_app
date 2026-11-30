enum Season { spring, summer, autumn, winter }

enum TimePeriod { morning, day, evening, night } // renamed to avoid conflict with Flutter's DayPeriod

enum WeatherType { sunny, cloudy, rainy, snowy }

extension SeasonInfo on Season {
  static Season current() {
    final m = DateTime.now().month;
    if (m >= 3 && m <= 5) return Season.spring;
    if (m >= 6 && m <= 8) return Season.summer;
    if (m >= 9 && m <= 11) return Season.autumn;
    return Season.winter;
  }
}

extension TimePeriodInfo on TimePeriod {
  static TimePeriod current() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 10) return TimePeriod.morning;
    if (h >= 10 && h < 17) return TimePeriod.day;
    if (h >= 17 && h < 21) return TimePeriod.evening;
    return TimePeriod.night;
  }
}
