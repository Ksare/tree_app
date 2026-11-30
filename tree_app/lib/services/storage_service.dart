import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/day_record.dart';
import '../models/tree_type.dart';
import '../models/achievement.dart';

class StorageService {
  static const _habitsKey = 'habits';
  static const _healthKey = 'tree_health';
  static const _streakKey = 'streak_days';
  static const _historyKey = 'history';
  static const _treeTypeKey = 'tree_type';
  static const _achievementsKey = 'achievements';
  static const _habitStatsKey = 'habit_stats';
  static const _notifEnabledKey = 'notif_enabled';
  static const _notifHourKey = 'notif_hour';
  static const _notifMinuteKey = 'notif_minute';
  static const _coinsKey = 'coins';
  static const _unlockedTreesKey = 'unlocked_trees';
  static const _restEndKey = 'rest_end';

  Future<List<Habit>> loadHabits() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_habitsKey);
      if (data == null || data.isEmpty) return _defaultHabits();
      final list = jsonDecode(data) as List;
      return list
          .map((e) => Habit.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return _defaultHabits();
    }
  }

  Future<int> loadHealth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_healthKey) ?? 50;
    } catch (_) {
      return 50;
    }
  }

  Future<int> loadStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_streakKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<List<DayRecord>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_historyKey);
      if (data == null || data.isEmpty) return [];
      final list = jsonDecode(data) as List;
      return list
          .map((e) => DayRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save({
    required List<Habit> habits,
    required int health,
    required int streak,
    required List<DayRecord> history,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setString(
            _habitsKey, jsonEncode(habits.map((h) => h.toJson()).toList())),
        prefs.setInt(_healthKey, health),
        prefs.setInt(_streakKey, streak),
        prefs.setString(_historyKey,
            jsonEncode(history.map((r) => r.toJson()).toList())),
      ]);
    } catch (_) {
      // data will be saved on next successful call
    }
  }

  Future<TreeType> loadTreeType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_treeTypeKey);
      return TreeType.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => TreeType.pine,
      );
    } catch (_) {
      return TreeType.pine;
    }
  }

  Future<void> saveTreeType(TreeType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_treeTypeKey, type.name);
    } catch (_) {}
  }

  Future<List<Achievement>> loadAchievements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_achievementsKey);
      if (data == null || data.isEmpty) return Achievement.all;
      final saved = jsonDecode(data) as List;
      final savedMap = {
        for (final e in saved)
          (e as Map<String, dynamic>)['id'] as String: e,
      };
      return Achievement.all.map((a) {
        final s = savedMap[a.id];
        if (s == null) return a;
        return Achievement.fromJson(s);
      }).toList();
    } catch (_) {
      return Achievement.all;
    }
  }

  Future<void> saveAchievements(List<Achievement> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _achievementsKey, jsonEncode(list.map((a) => a.toJson()).toList()));
    } catch (_) {}
  }

  Future<Map<String, int>> loadHabitStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_habitStatsKey);
      if (data == null || data.isEmpty) return {};
      final map = jsonDecode(data) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, v as int));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveHabitStats(Map<String, int> stats) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_habitStatsKey, jsonEncode(stats));
    } catch (_) {}
  }

  Future<int> loadCoins() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_coinsKey) ?? 0;
    } catch (_) { return 0; }
  }

  Future<void> saveCoins(int coins) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_coinsKey, coins);
    } catch (_) {}
  }

  Future<Set<String>> loadUnlockedTrees() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_unlockedTreesKey);
      return list?.toSet() ?? {'pine'};
    } catch (_) { return {'pine'}; }
  }

  Future<void> saveUnlockedTrees(Set<String> trees) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_unlockedTreesKey, trees.toList());
    } catch (_) {}
  }

  Future<DateTime?> loadRestEnd() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_restEndKey);
      return s != null ? DateTime.parse(s) : null;
    } catch (_) { return null; }
  }

  Future<void> saveRestEnd(DateTime? end) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (end == null) {
        await prefs.remove(_restEndKey);
      } else {
        await prefs.setString(_restEndKey, end.toIso8601String());
      }
    } catch (_) {}
  }

  Future<bool> loadNotifEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_notifEnabledKey) ?? false;
    } catch (_) { return false; }
  }

  Future<int> loadNotifHour() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_notifHourKey) ?? 20;
    } catch (_) { return 20; }
  }

  Future<int> loadNotifMinute() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_notifMinuteKey) ?? 0;
    } catch (_) { return 0; }
  }

  Future<void> saveNotifSettings(
      {required bool enabled, required int hour, required int minute}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setBool(_notifEnabledKey, enabled),
        prefs.setInt(_notifHourKey, hour),
        prefs.setInt(_notifMinuteKey, minute),
      ]);
    } catch (_) {}
  }

  List<Habit> _defaultHabits() => [];
}
