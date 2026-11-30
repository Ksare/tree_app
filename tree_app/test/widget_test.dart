import 'package:flutter_test/flutter_test.dart';
import 'package:tree_app/models/habit.dart';
import 'package:tree_app/models/day_record.dart';
import 'package:tree_app/constants.dart';

void main() {
  group('Habit model', () {
    test('fromJson parses correctly', () {
      final habit = Habit.fromJson({'id': '1', 'title': 'Спорт', 'done': true});
      expect(habit.id, '1');
      expect(habit.title, 'Спорт');
      expect(habit.done, true);
    });

    test('toJson round-trip', () {
      const habit = Habit(id: '2', title: 'Чтение', done: false);
      final json = habit.toJson();
      final restored = Habit.fromJson(json);
      expect(restored.id, habit.id);
      expect(restored.title, habit.title);
      expect(restored.done, habit.done);
    });

    test('copyWith changes only specified fields', () {
      const habit = Habit(id: '3', title: 'Вода');
      final updated = habit.copyWith(done: true);
      expect(updated.id, '3');
      expect(updated.title, 'Вода');
      expect(updated.done, true);
    });

    test('fromJson falls back to title as id when id missing', () {
      final habit = Habit.fromJson({'title': 'Сон', 'done': false});
      expect(habit.id, 'Сон');
    });
  });

  group('DayRecord model', () {
    test('fromJson / toJson round-trip', () {
      final date = DateTime(2025, 6, 1);
      final record =
          DayRecord(date: date, health: 70, streak: 3, progress: 0.8);
      final restored = DayRecord.fromJson(record.toJson());
      expect(restored.health, 70);
      expect(restored.streak, 3);
      expect(restored.progress, closeTo(0.8, 0.001));
      expect(restored.date.day, 1);
    });
  });

  group('AppConstants', () {
    test('health thresholds are ordered', () {
      expect(AppConstants.healthDead, lessThan(AppConstants.healthDry));
      expect(AppConstants.healthDry, lessThan(AppConstants.healthSprout));
      expect(AppConstants.healthSprout, lessThan(AppConstants.healthGrown));
    });

    test('progress thresholds are valid fractions', () {
      expect(AppConstants.progressThresholdHigh,
          greaterThan(AppConstants.progressThresholdLow));
      expect(AppConstants.progressThresholdHigh, lessThanOrEqualTo(1.0));
      expect(AppConstants.progressThresholdLow, greaterThanOrEqualTo(0.0));
    });
  });

  group('Tree stage logic', () {
    test('health maps to correct image stage', () {
      _expectStage(0, 'dead');
      _expectStage(10, 'dead');
      _expectStage(11, 'dry');
      _expectStage(30, 'dry');
      _expectStage(31, 'sprout');
      _expectStage(60, 'sprout');
      _expectStage(61, 'grown');
      _expectStage(85, 'grown');
      _expectStage(86, 'bloom');
      _expectStage(100, 'bloom');
    });
  });
}

void _expectStage(int health, String stage) {
  String imagePath;
  if (health <= AppConstants.healthDead) {
    imagePath = 'assets/images/dead.png';
  } else if (health <= AppConstants.healthDry) {
    imagePath = 'assets/images/dry.png';
  } else if (health <= AppConstants.healthSprout) {
    imagePath = 'assets/images/sprout.png';
  } else if (health <= AppConstants.healthGrown) {
    imagePath = 'assets/images/grown.png';
  } else {
    imagePath = 'assets/images/bloom.png';
  }
  expect(imagePath, contains(stage),
      reason: 'health=$health should map to $stage');
}
