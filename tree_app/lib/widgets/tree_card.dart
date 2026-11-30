import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../models/tree_level.dart';
import '../theme.dart';
import 'tree_canvas.dart';

class TreeCard extends StatelessWidget {
  const TreeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final mode = context.watch<ThemeProvider>().mode;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(mode),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          RepaintBoundary(
            child: TreeCanvas(health: provider.treeHealth, treeType: provider.treeType),
          ),
          const SizedBox(height: 8),
          // tree level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withAlpha(120),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${provider.treeLevel.emoji} ${provider.treeLevel.name}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _StatRow(
            icon: Icons.favorite,
            color: Colors.redAccent,
            label: 'Здоровье вашего дерева',
            value: '${provider.treeHealth}%',
          ),
          const SizedBox(height: 4),
          _StatRow(
            icon: Icons.local_fire_department,
            color: Colors.orange,
            label: 'Серия',
            value: '${provider.streakDays} дн.',
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: provider.progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                _progressColor(provider.progress),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Выполнено: ${(provider.progress * 100).toInt()}%',
            style: TextStyle(fontSize: 12, color: onSurface.withAlpha(130)),
          ),
        ],
      ),
    );
  }

  Color _progressColor(double progress) {
    if (progress >= 0.8) return Colors.green;
    if (progress >= 0.5) return Colors.orange;
    return Colors.redAccent;
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text('$label: ', style: const TextStyle(fontSize: 13)),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
