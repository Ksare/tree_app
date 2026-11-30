import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tree_app/models/habit_category.dart';
import 'package:tree_app/models/tree_type.dart';
import 'package:tree_app/providers/habit_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HabitProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    provider = HabitProvider();
    await provider.init();
  });

  tearDown(() => provider.dispose());

  test('restores coins, trees and rest mode across app restarts', () async {
    final end = DateTime.now().add(const Duration(days: 1));
    expect(
      await provider.importAll({
        ...provider.exportAll(),
        'coins': 125,
        'treeType': 'oak',
        'unlockedTrees': ['pine', 'oak', 'jacaranda'],
        'restEnd': end.toIso8601String(),
      }),
      isTrue,
    );

    final reloaded = HabitProvider();
    addTearDown(reloaded.dispose);
    await reloaded.init();
    expect(reloaded.coins, 125);
    expect(reloaded.treeType, TreeType.oak);
    expect(reloaded.isTreeUnlocked(TreeType.jacaranda), isTrue);
    expect(reloaded.restModeEnd, end);
    await reloaded.resetAll();
    expect(reloaded.treeType, TreeType.pine);
    expect(reloaded.restModeEnd, isNull);
  });

  test('rejects malformed backups without replacing current state', () async {
    await provider.addHabit('Читать', category: HabitCategory.other);
    final before = provider.habits.single.id;
    final success = await provider.importAll({
      'version': 1,
      'habits': <Object>[],
      'treeHealth': 75,
      'history': [
        {'date': 'invalid date'},
      ],
    });
    expect(success, isFalse);
    expect(provider.habits.single.id, before);
    expect(provider.treeHealth, 50);
  });

  test('records end-of-day health and grants a streak bonus once', () async {
    await provider.addHabit('Читать', category: HabitCategory.other);
    expect(
      await provider.importAll({...provider.exportAll(), 'streakDays': 6}),
      isTrue,
    );
    await provider.toggleHabit(provider.habits.single.id);
    await provider.simulateNextDay();
    expect(provider.history.last.health, 60);
    expect(provider.history.last.streak, 7);
    expect(provider.history.last.progress, 1);
    expect(provider.coins, 25);
    expect(provider.habits.single.effectiveDone, isFalse);

    await provider.toggleRestMode();
    await provider.simulateNextDay();
    expect(provider.streakDays, 7);
    expect(provider.coins, 25);
  });
}
