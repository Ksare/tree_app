import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../models/habit_category.dart';
import '../models/day_record.dart';
import '../models/tree_type.dart';
import '../models/tree_level.dart';
import '../models/achievement.dart';
import '../models/shop_item.dart';
import '../models/season.dart';
import '../services/storage_service.dart';
import '../constants.dart';

class HabitProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<Habit> _habits = [];
  int _treeHealth = 50;
  int _streakDays = 0;
  List<DayRecord> _history = [];
  TreeType _treeType = TreeType.pine;
  List<Achievement> _achievements = [];
  Map<String, int> _habitStats = {};
  int _coins = 0;
  Set<TreeType> _unlockedTrees = {TreeType.pine};
  DateTime? _restModeEnd; // null = not active
  bool _isLoaded = false;

  int _prevHealth = 50;
  List<Achievement> _newlyUnlocked = [];

  List<Habit> get habits => List.unmodifiable(_habits);
  int get treeHealth => _treeHealth;
  int get streakDays => _streakDays;
  List<DayRecord> get history => List.unmodifiable(_history);
  TreeType get treeType => _treeType;
  List<Achievement> get achievements => List.unmodifiable(_achievements);
  List<Achievement> get newlyUnlocked => List.unmodifiable(_newlyUnlocked);
  bool get isLoaded => _isLoaded;
  Map<String, int> get habitStats => Map.unmodifiable(_habitStats);
  int get coins => _coins;
  Set<TreeType> get unlockedTrees => Set.unmodifiable(_unlockedTrees);

  bool isTreeUnlocked(TreeType type) => _unlockedTrees.contains(type);

  bool get isRestMode {
    if (_restModeEnd == null) return false;
    return DateTime.now().isBefore(_restModeEnd!);
  }

  DateTime? get restModeEnd => _restModeEnd;

  // Days with 80%+ progress (for unlock conditions)
  int get goodDaysCount => _history.where((r) => r.progress >= 0.8).length;

  bool get canEarnOak => goodDaysCount >= 7;
  bool get canEarnJacaranda => goodDaysCount >= 30;

  TreeLevel get treeLevel => TreeLevelInfo.fromHealth(_treeHealth);

  double get progress {
    if (_habits.isEmpty) return 0;
    return _habits.where((h) => h.effectiveDone).length / _habits.length;
  }

  void clearNewlyUnlocked() {
    _newlyUnlocked = [];
  }

  Future<void> init() async {
    _habits = await _storage.loadHabits();
    _treeHealth = await _storage.loadHealth();
    _streakDays = await _storage.loadStreak();
    _history = await _storage.loadHistory();
    _treeType = await _storage.loadTreeType();
    _achievements = await _storage.loadAchievements();
    _habitStats = await _storage.loadHabitStats();
    _coins = await _storage.loadCoins();
    _restModeEnd = await _storage.loadRestEnd();
    final unlockedNames = await _storage.loadUnlockedTrees();
    _unlockedTrees = TreeType.values
        .where((t) => unlockedNames.contains(t.name))
        .toSet();
    if (_unlockedTrees.isEmpty) _unlockedTrees = {TreeType.pine};
    _prevHealth = _treeHealth;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setTreeType(TreeType type) async {
    if (type != _treeType) {
      _treeHealth = 50;
      await _save();
    }
    _treeType = type;
    notifyListeners();
    await _storage.saveTreeType(type);
  }

  Future<void> toggleHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final h = _habits[index];
    if (!h.isCounter) {
      _habits[index] = h.copyWith(done: !h.done);
    }
    _checkAchievements();
    notifyListeners();
    await _save();
  }

  Future<void> incrementCounter(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final h = _habits[index];
    if (!h.isCounter) return;
    final next = (h.currentCount + 1).clamp(0, h.targetCount!);
    _habits[index] = h.copyWith(currentCount: next);
    _checkAchievements();
    notifyListeners();
    await _save();
  }

  Future<void> decrementCounter(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final h = _habits[index];
    if (!h.isCounter) return;
    final next = (h.currentCount - 1).clamp(0, h.targetCount!);
    _habits[index] = h.copyWith(currentCount: next);
    notifyListeners();
    await _save();
  }

  Future<void> addHabit(
    String title, {
    required HabitCategory category,
    int? targetCount,
  }) async {
    final id = '${DateTime.now().microsecondsSinceEpoch}_${_habits.length}';
    _habits.add(
      Habit(id: id, title: title, category: category, targetCount: targetCount),
    );
    _checkAchievements();
    notifyListeners();
    await _save();
  }

  /// Adds multiple habits in one batch — single notifyListeners() call.
  Future<void> addHabits(
    List<({String title, HabitCategory category})> defs,
  ) async {
    final existing = _habits.map((h) => h.title.toLowerCase()).toSet();
    int added = 0;
    for (final def in defs) {
      if (!existing.contains(def.title.toLowerCase())) {
        final id = '${DateTime.now().microsecondsSinceEpoch}_${_habits.length}';
        _habits.add(Habit(id: id, title: def.title, category: def.category));
        existing.add(def.title.toLowerCase());
        added++;
      }
    }
    if (added == 0) return;
    _checkAchievements();
    notifyListeners();
    await _save();
  }

  Future<void> removeHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> reorderHabits(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final item = _habits.removeAt(oldIndex);
    _habits.insert(newIndex, item);
    notifyListeners();
    await _save();
  }

  Future<void> editNote(String id, String note) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(note: note);
    notifyListeners();
    await _save();
  }

  Future<void> editHabit(String id, String newTitle) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(title: newTitle);
    notifyListeners();
    await _save();
  }

  Future<void> toggleRestMode() async {
    if (isRestMode) {
      _restModeEnd = null;
    } else {
      _restModeEnd = DateTime.now().add(const Duration(days: 7));
    }
    await _storage.saveRestEnd(_restModeEnd);
    notifyListeners();
  }

  Future<void> simulateNextDay({WeatherType? weather}) async {
    final dayProgress = progress;
    final previousStreak = _streakDays;
    _prevHealth = _treeHealth;

    if (dayProgress >= AppConstants.progressThresholdHigh) {
      _streakDays += 1;
      _treeHealth += AppConstants.healthGainHigh;
    } else if (dayProgress >= AppConstants.progressThresholdLow) {
      _streakDays += 1;
      _treeHealth += AppConstants.healthGainLow;
    } else if (!isRestMode) {
      // rest mode: no penalty, no streak reset
      _streakDays = 0;
      _treeHealth -= AppConstants.healthLoss;
    }

    _treeHealth = _treeHealth.clamp(0, 100);

    // weather bonus: rain feeds the tree +5
    if (weather == WeatherType.rainy || weather == WeatherType.snowy) {
      _treeHealth = (_treeHealth + 5).clamp(0, 100);
    }

    // earn coins
    if (dayProgress >= 1.0) {
      _coins += 15; // perfect day bonus
    } else if (dayProgress >= 0.8) {
      _coins += 10;
    } else if (dayProgress >= 0.5) {
      _coins += 5;
    }
    // streak milestone bonus every 7 days
    if (_streakDays > previousStreak && _streakDays % 7 == 0) _coins += 10;

    _history.add(
      DayRecord(
        date: DateTime.now(),
        health: _treeHealth,
        streak: _streakDays,
        progress: dayProgress,
      ),
    );
    _checkTreeUnlocks();

    // record completions before reset
    for (final h in _habits) {
      if (h.effectiveDone) {
        _habitStats[h.title] = (_habitStats[h.title] ?? 0) + 1;
      }
    }
    // reset habits
    _habits = _habits
        .map((h) => h.copyWith(done: false, currentCount: 0, clearNote: true))
        .toList();

    _checkAchievements(dayProgress: dayProgress);
    notifyListeners();
    await Future.wait([
      _save(),
      _storage.saveCoins(_coins),
      _storage.saveHabitStats(_habitStats),
      _storage.saveUnlockedTrees(_unlockedTrees.map((t) => t.name).toSet()),
    ]);
  }

  Future<void> resetAll() async {
    _habits = [
      const Habit(id: '1', title: 'Спорт'),
      const Habit(id: '2', title: 'Чтение'),
      const Habit(id: '3', title: 'Вода'),
      const Habit(id: '4', title: 'Сон'),
    ];
    _treeHealth = 50;
    _prevHealth = _treeHealth;
    _streakDays = 0;
    _treeType = TreeType.pine;
    _history = [];
    _achievements = Achievement.all;
    _newlyUnlocked = [];
    _habitStats = {};
    _coins = 0;
    _unlockedTrees = {TreeType.pine};
    _restModeEnd = null;
    notifyListeners();
    await _saveRestoredProgress();
  }

  // ── Shop ──────────────────────────────────────────────────────────────────

  /// Buy a shop item. Returns error message or null on success.
  Future<String?> buyItem(ShopItem item) async {
    if (_coins < item.price) {
      return 'Недостаточно монет (нужно ${item.price}, есть $_coins)';
    }
    switch (item.id) {
      case ShopItemId.fertilizer:
        _treeHealth = (_treeHealth + 15).clamp(0, 100);
      case ShopItemId.superFertilizer:
        _treeHealth = (_treeHealth + 30).clamp(0, 100);
      case ShopItemId.unlockOak:
        if (_unlockedTrees.contains(TreeType.oak)) return 'Уже разблокировано';
        _unlockedTrees.add(TreeType.oak);
        await _storage.saveUnlockedTrees(
          _unlockedTrees.map((t) => t.name).toSet(),
        );
      case ShopItemId.unlockJacaranda:
        if (_unlockedTrees.contains(TreeType.jacaranda)) {
          return 'Уже разблокировано';
        }
        _unlockedTrees.add(TreeType.jacaranda);
        await _storage.saveUnlockedTrees(
          _unlockedTrees.map((t) => t.name).toSet(),
        );
    }
    _coins -= item.price;
    await _storage.saveCoins(_coins);
    await _save();
    notifyListeners();
    return null; // success
  }

  /// Unlock a tree for free if conditions are met (called automatically).
  void _checkTreeUnlocks() {
    if (canEarnOak) _unlockedTrees.add(TreeType.oak);
    if (canEarnJacaranda) _unlockedTrees.add(TreeType.jacaranda);
  }

  // ── Achievement checking ───────────────────────────────────────────────────

  void _checkAchievements({double? dayProgress}) {
    final newly = <Achievement>[];

    for (int i = 0; i < _achievements.length; i++) {
      final a = _achievements[i];
      if (a.unlocked) continue;

      bool unlock = false;
      switch (a.id) {
        case 'first_day':
          unlock = _streakDays >= 1 || _history.isNotEmpty;
        case 'streak_7':
          unlock = _streakDays >= 7;
        case 'streak_30':
          unlock = _streakDays >= 30;
        case 'streak_100':
          unlock = _streakDays >= 100;
        case 'perfect_day':
          unlock = dayProgress == 1.0 && _habits.isNotEmpty;
        case 'legendary_tree':
          unlock = _treeHealth >= 86;
        case 'resurrection':
          unlock = _prevHealth <= 10 && _treeHealth >= 50;
        case 'collector':
          unlock = _habits.length >= 7;
      }

      if (unlock) {
        _achievements[i] = a.copyWith(
          unlocked: true,
          unlockedAt: DateTime.now(),
        );
        newly.add(_achievements[i]);
      }
    }

    if (newly.isNotEmpty) {
      _newlyUnlocked = [..._newlyUnlocked, ...newly];
      _storage.saveAchievements(_achievements);
    }
  }

  /// Returns all data as a Map for export.
  Map<String, dynamic> exportAll() => {
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'habits': _habits.map((h) => h.toJson()).toList(),
    'treeHealth': _treeHealth,
    'streakDays': _streakDays,
    'history': _history.map((r) => r.toJson()).toList(),
    'treeType': _treeType.name,
    'achievements': _achievements.map((a) => a.toJson()).toList(),
    'habitStats': _habitStats,
    'coins': _coins,
    'unlockedTrees': _unlockedTrees.map((t) => t.name).toList(),
    'restEnd': _restModeEnd?.toIso8601String(),
  };

  /// Restores all data from an exported Map. Returns true on success.
  Future<bool> importAll(Map<String, dynamic> data) async {
    try {
      final version = data['version'];
      if (version != null && version != 1) return false;
      final habitsRaw = data['habits'] as List;
      final historyRaw = data['history'] as List?;
      final statsRaw = data['habitStats'] as Map?;
      final achievementsRaw = data['achievements'] as List?;

      final habits = habitsRaw
          .map((e) => Habit.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final ids = <String>{};
      for (final habit in habits) {
        final target = habit.targetCount;
        if (habit.id.isEmpty ||
            !ids.add(habit.id) ||
            habit.title.trim().isEmpty ||
            habit.currentCount < 0 ||
            (target != null && (target < 1 || habit.currentCount > target))) {
          return false;
        }
      }
      final health = (data['treeHealth'] as int?) ?? 50;
      final streak = (data['streakDays'] as int?) ?? 0;
      final coins = (data['coins'] as int?) ?? 0;
      if (health < 0 || health > 100 || streak < 0 || coins < 0) return false;

      final history =
          historyRaw
              ?.map(
                (e) => DayRecord.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList() ??
          <DayRecord>[];
      if (history.any(
        (r) =>
            r.health < 0 ||
            r.health > 100 ||
            r.streak < 0 ||
            !r.progress.isFinite ||
            r.progress < 0 ||
            r.progress > 1,
      )) {
        return false;
      }
      final stats = statsRaw != null
          ? {for (final e in statsRaw.entries) e.key as String: e.value as int}
          : <String, int>{};
      if (stats.values.any((count) => count < 0)) return false;
      final achievements = achievementsRaw != null
          ? achievementsRaw
                .map(
                  (e) =>
                      Achievement.fromJson(Map<String, dynamic>.from(e as Map)),
                )
                .toList()
          : Achievement.all;

      final typeName = data['treeType'] as String?;
      final treeType = TreeType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => TreeType.pine,
      );
      final unlockedNames = (data['unlockedTrees'] as List?)
          ?.cast<String>()
          .toSet();
      final unlockedTrees = {
        TreeType.pine,
        treeType,
        for (final type in TreeType.values)
          if (unlockedNames?.contains(type.name) ?? false) type,
      };
      final restEnd = data['restEnd'] as String?;
      final restModeEnd = restEnd == null ? null : DateTime.parse(restEnd);

      _habits = habits;
      _treeHealth = health;
      _prevHealth = health;
      _streakDays = streak;
      _history = history;
      _habitStats = stats;
      _achievements = achievements;
      _newlyUnlocked = [];
      _treeType = treeType;
      _coins = coins;
      _unlockedTrees = unlockedTrees;
      _restModeEnd = restModeEnd;
    } catch (_) {
      return false;
    }
    notifyListeners();
    await _saveRestoredProgress();
    return true;
  }

  Future<void> _saveRestoredProgress() async {
    await Future.wait([
      _save(),
      _storage.saveAchievements(_achievements),
      _storage.saveHabitStats(_habitStats),
      _storage.saveTreeType(_treeType),
      _storage.saveCoins(_coins),
      _storage.saveUnlockedTrees(_unlockedTrees.map((t) => t.name).toSet()),
      _storage.saveRestEnd(_restModeEnd),
    ]);
  }

  Future<void> _save() async {
    await _storage.save(
      habits: _habits,
      health: _treeHealth,
      streak: _streakDays,
      history: _history,
    );
  }
}
