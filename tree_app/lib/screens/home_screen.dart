import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit_category.dart';
import '../models/season.dart';
import '../providers/habit_provider.dart';
import '../providers/environment_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/tree_card.dart';
import '../widgets/habit_tile.dart';
import '../widgets/weather_overlay.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showTemplatesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _TemplatesSheet(),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const _AddHabitDialog(),
    );
  }

  Future<void> _confirmNextDay(BuildContext context) async {
    // Capture weather before async gap to avoid context issues
    final weather = context.read<EnvironmentProvider>().weather;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новый день'),
        content: const Text(
            'Прогресс сохранится в историю, привычки сбросятся. Продолжить?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<HabitProvider>().simulateNextDay(weather: weather);
      if (context.mounted) _showNewAchievements(context);
    }
  }

  void _showNewAchievements(BuildContext context) {
    final provider = context.read<HabitProvider>();
    final newly = provider.newlyUnlocked;
    if (newly.isEmpty) return;
    provider.clearNewlyUnlocked();
    for (final a in newly) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Text(a.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Достижение: ${a.title}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          backgroundColor: Colors.green.shade700,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
    // Particle celebration overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _AchievementParticles(
        onComplete: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );
    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final env = context.watch<EnvironmentProvider>();
    final themeMode = context.watch<ThemeProvider>().mode;
    final isDarkTheme = themeMode != AppThemeMode.light;
    final scheme = Theme.of(context).colorScheme;
    final weather = env.weather;
    final gradientColors = env.backgroundGradientDark(isDarkTheme);

    return Scaffold(
      body: Stack(
        children: [
          // day/night gradient background
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(seconds: 2),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradientColors,
                ),
              ),
            ),
          ),

          // weather overlay — RepaintBoundary isolates 60fps repaints from the rest of the screen
          Positioned.fill(
            child: RepaintBoundary(
              child: IgnorePointer(
                child: WeatherOverlay(weather: weather),
              ),
            ),
          ),

          // main content
          SafeArea(
            child: Column(
              children: [
                // AppBar manually
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Моё дерево',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      // coins
                      _CoinsChip(coins: provider.coins),
                      const SizedBox(width: 8),
                      // weather + time indicator
                      _WeatherChip(weather: weather, period: env.timePeriod),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const TreeCard(),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmNextDay(context),
                                icon: const Icon(Icons.skip_next, size: 18),
                                label: const Text('Следующий день'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              onPressed: () => _showTemplatesSheet(context),
                              icon: const Icon(Icons.auto_awesome, size: 18),
                              tooltip: 'Шаблоны привычек',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                  minWidth: 40, minHeight: 40),
                            ),
                            const SizedBox(width: 6),
                            IconButton.filled(
                              onPressed: () => _showAddDialog(context),
                              icon: const Icon(Icons.add, size: 20),
                              tooltip: 'Добавить привычку',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                  minWidth: 40, minHeight: 40),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: provider.habits.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Нет привычек.\nНажми + чтобы добавить.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            color: scheme.onSurface
                                                .withAlpha(120)),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _showTemplatesSheet(context),
                                        icon: const Icon(Icons.auto_awesome,
                                            size: 16),
                                        label: const Text('Готовые шаблоны'),
                                      ),
                                    ],
                                  ),
                                )
                              : ReorderableListView.builder(
                                  padding: const EdgeInsets.only(bottom: 80),
                                  itemCount: provider.habits.length,
                                  onReorder: (oldIndex, newIndex) =>
                                      provider.reorderHabits(
                                          oldIndex, newIndex),
                                  itemBuilder: (context, i) => Padding(
                                    key: ValueKey(provider.habits[i].id),
                                    padding:
                                        const EdgeInsets.only(bottom: 6),
                                    child: HabitTile(
                                        habit: provider.habits[i]),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }
}

// ── Coins chip ────────────────────────────────────────────────────────────────

class _CoinsChip extends StatelessWidget {
  final int coins;
  const _CoinsChip({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.shade700.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade700.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text('$coins',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber.shade800)),
        ],
      ),
    );
  }
}

// ── Weather chip ──────────────────────────────────────────────────────────────

class _WeatherChip extends StatelessWidget {
  final WeatherType weather;
  final TimePeriod period;
  const _WeatherChip({required this.weather, required this.period});

  @override
  Widget build(BuildContext context) {
    final weatherEmoji = switch (weather) {
      WeatherType.sunny => '☀️',
      WeatherType.cloudy => '☁️',
      WeatherType.rainy => '🌧️',
      WeatherType.snowy => '❄️',
    };
    final periodEmoji = switch (period) {
      TimePeriod.morning => '🌅',
      TimePeriod.day => '🌞',
      TimePeriod.evening => '🌆',
      TimePeriod.night => '🌙',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withAlpha(160),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('$periodEmoji $weatherEmoji',
          style: const TextStyle(fontSize: 14)),
    );
  }
}

// ── Add Habit Dialog ──────────────────────────────────────────────────────────

class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog();

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final _titleCtrl = TextEditingController();
  final _countCtrl = TextEditingController(text: '8');
  HabitCategory _category = HabitCategory.other;
  bool _isCounter = false;
  String? _errorText;
  String? _countError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _countCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _titleCtrl.text.trim();
    final title = raw.isEmpty ? _category.label : raw;

    final habits = context.read<HabitProvider>().habits;
    final duplicate =
        habits.any((h) => h.title.toLowerCase() == title.toLowerCase());
    if (duplicate) {
      setState(() => _errorText = 'Привычка уже добавлена');
      return;
    }

    final target = _isCounter ? int.tryParse(_countCtrl.text.trim()) : null;
    if (_isCounter && (target == null || target < 1)) {
      setState(() => _countError = 'Введите целое число больше нуля');
      return;
    }
    context.read<HabitProvider>().addHabit(
          title,
          category: _category,
          targetCount: target,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text('Новая привычка'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Например: Медитация',
                labelText: 'Название',
                helperText: 'Оставь пустым — будет название категории',
                errorText: _errorText,
              ),
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text('Категория',
                style: TextStyle(
                    fontSize: 13, color: scheme.onSurface.withAlpha(160))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitCategory.values.map((cat) {
                final selected = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? cat.color.withAlpha(50)
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? cat.color
                            : scheme.outline.withAlpha(60),
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text('${cat.emoji} ${cat.label}',
                        style: TextStyle(
                            fontSize: 12,
                            color: selected ? cat.color : null)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Счётчик',
                      style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface.withAlpha(160))),
                ),
                Switch(
                  value: _isCounter,
                  onChanged: (v) => setState(() => _isCounter = v),
                  activeThumbColor: scheme.primary,
                ),
              ],
            ),
            if (_isCounter)
              TextField(
                controller: _countCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Цель (количество)',
                  hintText: '8',
                  errorText: _countError,
                ),
                onChanged: (_) {
                  if (_countError != null) setState(() => _countError = null);
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Добавить'),
        ),
      ],
    );
  }
}

// ── Templates bottom sheet ────────────────────────────────────────────────────

class _TemplatesSheet extends StatelessWidget {
  const _TemplatesSheet();

  static const _templates = [
    _Template(
      name: 'Утренняя рутина',
      emoji: '🌅',
      habits: [
        _HabitDef('Зарядка', HabitCategory.sport),
        _HabitDef('Медитация', HabitCategory.mindfulness),
        _HabitDef('Стакан воды', HabitCategory.water),
        _HabitDef('Чтение 20 минут', HabitCategory.study),
      ],
    ),
    _Template(
      name: 'Здоровье',
      emoji: '❤️',
      habits: [
        _HabitDef('Выпить 8 стаканов воды', HabitCategory.water),
        _HabitDef('Сон 8 часов', HabitCategory.sleep),
        _HabitDef('Витамины', HabitCategory.health),
        _HabitDef('Прогулка', HabitCategory.sport),
      ],
    ),
    _Template(
      name: 'Спорт',
      emoji: '🏃',
      habits: [
        _HabitDef('Тренировка', HabitCategory.sport),
        _HabitDef('Растяжка', HabitCategory.sport),
        _HabitDef('Протеин', HabitCategory.food),
        _HabitDef('10 000 шагов', HabitCategory.sport),
      ],
    ),
    _Template(
      name: 'Учёба',
      emoji: '📚',
      habits: [
        _HabitDef('Чтение', HabitCategory.study),
        _HabitDef('Курс / урок', HabitCategory.study),
        _HabitDef('Повторение заметок', HabitCategory.study),
        _HabitDef('Без соцсетей 2 часа', HabitCategory.mindfulness),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (_, controller) => Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: scheme.outline.withAlpha(80),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Шаблоны привычек',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _templates
                  .map((t) => _TemplateTile(template: t))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  final _Template template;
  const _TemplateTile({required this.template});

  Future<void> _apply(BuildContext context) async {
    final provider = context.read<HabitProvider>();
    // Add all habits in one batch — single rebuild instead of N rebuilds
    await provider.addHabits(
      template.habits
          .map((h) => (title: h.title, category: h.category))
          .toList(),
    );
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outline.withAlpha(50)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(template.emoji,
                    style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(template.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                FilledButton(
                  onPressed: () => _apply(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Добавить'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: template.habits
                  .map((h) => Chip(
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        label: Text(
                            '${h.category.emoji} ${h.title}',
                            style: const TextStyle(fontSize: 11)),
                        padding: const EdgeInsets.all(0),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Template {
  final String name, emoji;
  final List<_HabitDef> habits;
  const _Template(
      {required this.name,
      required this.emoji,
      required this.habits});
}

class _HabitDef {
  final String title;
  final HabitCategory category;
  const _HabitDef(this.title, this.category);
}

// ── Achievement particles overlay ─────────────────────────────────────────────

class _AchievementParticles extends StatefulWidget {
  final VoidCallback onComplete;
  const _AchievementParticles({required this.onComplete});

  @override
  State<_AchievementParticles> createState() => _AchievementParticlesState();
}

class _AchievementParticlesState extends State<_AchievementParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Particle> _particles;

  static const _emojis = ['🍃', '⭐', '✨', '🌟', '💚', '🌿', '🏅', '🎉'];

  @override
  void initState() {
    super.initState();
    final rand = Random();
    // 30 particles instead of 45 — lighter on weak devices
    _particles = List.generate(30, (_) => _Particle(
      x: rand.nextDouble(),
      y: -0.05 - rand.nextDouble() * 0.15,
      vx: (rand.nextDouble() - 0.5) * 0.4,
      vy: 0.5 + rand.nextDouble() * 0.9,
      emoji: _emojis[rand.nextInt(_emojis.length)],
      delay: rand.nextDouble() * 0.5,
      size: 14 + rand.nextDouble() * 14,
      spin: (rand.nextDouble() - 0.5) * 6,
    ));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    // addStatusListener is safe on disposal; .then() is not
    _ctrl.addStatusListener(_onStatus);
    _ctrl.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _ctrl.removeStatusListener(_onStatus);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
          final t = _ctrl.value;
          return Stack(
            children: _particles
                .where((p) => t >= p.delay)
                .map((p) {
                  final pt =
                      ((t - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
                  final x = p.x + p.vx * pt;
                  final y = p.y + p.vy * pt;
                  final opacity = pt < 0.75
                      ? 1.0
                      : (1.0 - (pt - 0.75) / 0.25).clamp(0.0, 1.0);
                  return Positioned(
                    left: x * size.width,
                    top: y * size.height,
                    child: Transform.rotate(
                      angle: p.spin * pt,
                      child: Opacity(
                        opacity: opacity,
                        child: Text(
                          p.emoji,
                          style: TextStyle(fontSize: p.size),
                        ),
                      ),
                    ),
                  );
                })
                .toList(),
          );
        },
        ),
      ),
    );
  }
}

class _Particle {
  final double x, y, vx, vy, delay, size, spin;
  final String emoji;

  const _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.emoji,
    required this.delay,
    required this.size,
    required this.spin,
  });
}
