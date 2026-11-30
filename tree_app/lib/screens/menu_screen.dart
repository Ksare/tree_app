import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/tree_canvas.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  Future<bool> _hasStarted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_started') ?? false;
  }

  void _startGame(BuildContext context, bool hasStarted) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            hasStarted ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('О приложении'),
        content: const Text(
          'Tree Habit — трекер привычек с живым деревом.\n\n'
          'Версия: 1.0\n'
          'Разработано с Flutter.\n\n'
          'Выполняйте привычки каждый день и наблюдайте как ваше дерево растёт.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeProvider>().mode;
    final provider = context.watch<HabitProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: FutureBuilder<bool>(
        future: _hasStarted(),
        builder: (context, snapshot) {
          final hasStarted = snapshot.data ?? false;

          return Stack(
            children: [
              // background gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: mode == AppThemeMode.light
                        ? [const Color(0xFFD4EDDA), const Color(0xFFF4FAF2)]
                        : mode == AppThemeMode.green
                        ? [const Color(0xFF0D1A0D), const Color(0xFF1A2318)]
                        : [const Color(0xFF0A0A0A), const Color(0xFF121212)],
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    const Spacer(),

                    // tree animation
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.7, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: TreeCanvas(
                        health: provider.treeHealth,
                        treeType: provider.treeType,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Tree Habit',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Расти вместе со своим деревом',
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurface.withAlpha(150),
                      ),
                    ),

                    if (hasStarted) ...[
                      const SizedBox(height: 12),
                      _TreeHealthBadge(health: provider.treeHealth),
                    ],

                    const Spacer(),

                    // buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          _MenuButton(
                            icon: hasStarted
                                ? Icons.play_arrow_rounded
                                : Icons.park_outlined,
                            label: hasStarted
                                ? 'Продолжить'
                                : 'Посадить дерево',
                            filled: true,
                            onTap: () => _startGame(context, hasStarted),
                          ),
                          const SizedBox(height: 12),
                          _MenuButton(
                            icon: Icons.settings_outlined,
                            label: 'Настройки',
                            onTap: () => _openSettings(context),
                          ),
                          const SizedBox(height: 12),
                          _MenuButton(
                            icon: Icons.info_outline,
                            label: 'О приложении',
                            onTap: () => _showAbout(context),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TreeHealthBadge extends StatelessWidget {
  final int health;
  const _TreeHealthBadge({required this.health});

  @override
  Widget build(BuildContext context) {
    final color = health > 60
        ? Colors.green
        : health > 30
        ? Colors.orange
        : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            'Здоровье дерева: $health%',
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label, style: const TextStyle(fontSize: 16)),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
