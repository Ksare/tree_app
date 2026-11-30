import 'package:flutter/material.dart';

enum HabitCategory {
  sport,
  food,
  water,
  sleep,
  study,
  health,
  mindfulness,
  other,
}

extension HabitCategoryInfo on HabitCategory {
  String get label {
    switch (this) {
      case HabitCategory.sport:        return 'Спорт';
      case HabitCategory.food:         return 'Питание';
      case HabitCategory.water:        return 'Вода';
      case HabitCategory.sleep:        return 'Сон';
      case HabitCategory.study:        return 'Учёба';
      case HabitCategory.health:       return 'Здоровье';
      case HabitCategory.mindfulness:  return 'Медитация';
      case HabitCategory.other:        return 'Другое';
    }
  }

  String get emoji {
    switch (this) {
      case HabitCategory.sport:        return '🏃';
      case HabitCategory.food:         return '🥗';
      case HabitCategory.water:        return '💧';
      case HabitCategory.sleep:        return '😴';
      case HabitCategory.study:        return '📚';
      case HabitCategory.health:       return '❤️';
      case HabitCategory.mindfulness:  return '🧘';
      case HabitCategory.other:        return '⭐';
    }
  }

  Color get color {
    switch (this) {
      case HabitCategory.sport:        return Colors.orange;
      case HabitCategory.food:         return Colors.green;
      case HabitCategory.water:        return Colors.blue;
      case HabitCategory.sleep:        return Colors.indigo;
      case HabitCategory.study:        return Colors.amber;
      case HabitCategory.health:       return Colors.red;
      case HabitCategory.mindfulness:  return Colors.purple;
      case HabitCategory.other:        return Colors.teal;
    }
  }
}
