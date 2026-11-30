import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../models/achievement.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final achievements = context.watch<HabitProvider>().achievements;
    final unlocked = achievements.where((a) => a.unlocked).length;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Достижения'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: scheme.onSurface,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withAlpha(80),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text('🏅', style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$unlocked из ${achievements.length} разблокировано',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: scheme.onSurface),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: achievements.isEmpty
                                ? 0
                                : unlocked / achievements.length,
                            minHeight: 8,
                            backgroundColor: scheme.outline.withAlpha(40),
                            valueColor: AlwaysStoppedAnimation(scheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: achievements.length,
              itemBuilder: (_, i) => _AchievementTile(a: achievements[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final Achievement a;
  const _AchievementTile({required this.a});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locked = !a.unlocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: locked
            ? scheme.surface.withAlpha(120)
            : scheme.primaryContainer.withAlpha(60),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: locked
              ? scheme.outline.withAlpha(40)
              : scheme.primary.withAlpha(100),
        ),
      ),
      child: ListTile(
        leading: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: locked
                    ? scheme.outline.withAlpha(30)
                    : scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                locked ? '🔒' : a.emoji,
                style: TextStyle(fontSize: locked ? 18 : 22),
              ),
            ),
            if (a.unlocked)
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 1.5),
                ),
                child: const Icon(Icons.check, size: 10, color: Colors.white),
              ),
          ],
        ),
        title: Text(
          a.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: locked
                ? scheme.onSurface.withAlpha(100)
                : scheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.description,
              style: TextStyle(
                fontSize: 12,
                color: locked
                    ? scheme.onSurface.withAlpha(80)
                    : scheme.onSurface.withAlpha(170),
              ),
            ),
            if (a.unlockedAt != null) ...[
              const SizedBox(height: 2),
              Text(
                _formatDate(a.unlockedAt!),
                style: TextStyle(
                    fontSize: 11, color: scheme.primary.withAlpha(180)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}
