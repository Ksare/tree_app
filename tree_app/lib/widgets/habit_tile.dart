import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../models/habit_category.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';

class HabitTile extends StatefulWidget {
  final Habit habit;
  const HabitTile({super.key, required this.habit});

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    if (widget.habit.isCounter) return;
    final soundEnabled = context.read<ThemeProvider>().soundEnabled;
    if (soundEnabled) HapticFeedback.lightImpact();
    // Fire animation and toggle simultaneously — no waiting before toggle
    _controller.reverse().then((_) { if (mounted) _controller.forward(); });
    await context.read<HabitProvider>().toggleHabit(widget.habit.id);
  }

  void _showEditDialog(BuildContext context) {
    final provider = context.read<HabitProvider>();
    final titleCtrl = TextEditingController(text: widget.habit.title);
    final noteCtrl = TextEditingController(text: widget.habit.note);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Изменить привычку'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration:
                  const InputDecoration(labelText: 'Название привычки'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Заметка на сегодня',
                hintText: 'Что сделал? Как прошло?',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              provider.removeHabit(widget.habit.id);
            },
            child: const Text('Удалить'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final t = titleCtrl.text.trim();
              if (t.isNotEmpty) {
                provider.editHabit(widget.habit.id, t);
              }
              provider.editNote(widget.habit.id, noteCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.habit;
    final scheme = Theme.of(context).colorScheme;
    final isDone = h.effectiveDone;
    final catColor = h.category.color;

    return ScaleTransition(
      scale: _controller,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDone ? catColor.withAlpha(25) : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDone
                ? catColor.withAlpha(120)
                : scheme.outline.withAlpha(50),
          ),
        ),
        child: h.isCounter
            ? _CounterContent(habit: h, onLongPress: _showEditDialog)
            : _CheckboxContent(
                habit: h,
                onTap: _onTap,
                onLongPress: _showEditDialog,
              ),
      ),
    );
  }
}

// ── Simple checkbox habit ──────────────────────────────────────────────────

class _CheckboxContent extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final void Function(BuildContext) onLongPress;

  const _CheckboxContent({
    required this.habit,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = habit.done;
    final catColor = habit.category.color;

    return ListTile(
      onTap: onTap,
      onLongPress: () => onLongPress(context),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // category emoji
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: catColor.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(habit.category.emoji,
                style: const TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 8),
          // done indicator
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              key: ValueKey(isDone),
              color: isDone ? catColor : Colors.grey,
              size: 22,
            ),
          ),
        ],
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            habit.title,
            style: TextStyle(
              decoration: isDone
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              color: isDone ? Colors.grey : null,
            ),
          ),
          if (habit.note.isNotEmpty)
            Text(
              habit.note,
              style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

// ── Counter habit ──────────────────────────────────────────────────────────

class _CounterContent extends StatelessWidget {
  final Habit habit;
  final void Function(BuildContext) onLongPress;

  const _CounterContent({
    required this.habit,
    required this.onLongPress,
  });

  void _increment(BuildContext context) =>
      context.read<HabitProvider>().incrementCounter(habit.id);
  void _decrement(BuildContext context) =>
      context.read<HabitProvider>().decrementCounter(habit.id);

  @override
  Widget build(BuildContext context) {
    final catColor = habit.category.color;
    final isDone = habit.isCounterDone;
    final progress =
        habit.currentCount / (habit.targetCount ?? 1).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // emoji
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: catColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(habit.category.emoji,
                    style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onLongPress: () => onLongPress(context),
                  child: Text(
                    habit.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      decoration: isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isDone ? Colors.grey : null,
                    ),
                  ),
                ),
              ),
              // counter controls
              _CounterButton(
                icon: Icons.remove,
                onTap: () => _decrement(context),
                color: catColor,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${habit.currentCount}/${habit.targetCount}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDone ? catColor : null),
                ),
              ),
              _CounterButton(
                icon: Icons.add,
                onTap: isDone ? null : () => _increment(context),
                color: catColor,
              ),
              // gap so counter doesn't overlap the ReorderableListView drag handle
              const SizedBox(width: 40),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: catColor.withAlpha(30),
              valueColor: AlwaysStoppedAnimation(catColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  const _CounterButton(
      {required this.icon, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: onTap == null ? Colors.grey.withAlpha(30) : color.withAlpha(30),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            size: 16, color: onTap == null ? Colors.grey : color),
      ),
    );
  }
}
