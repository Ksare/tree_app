import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tree_type.dart';
import '../providers/habit_provider.dart';
import '../widgets/tree_canvas.dart';
import 'main_shell.dart';

class TreeSelectionScreen extends StatefulWidget {
  const TreeSelectionScreen({super.key, this.isFirstRun = false});

  final bool isFirstRun;

  @override
  State<TreeSelectionScreen> createState() => _TreeSelectionScreenState();
}

class _TreeSelectionScreenState extends State<TreeSelectionScreen> {
  TreeType _selected = TreeType.pine;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = context.read<HabitProvider>().treeType;
  }

  void _confirm() async {
    final provider = context.read<HabitProvider>();
    if (_saving || !provider.isTreeUnlocked(_selected)) return;
    setState(() => _saving = true);
    await provider.setTreeType(_selected);
    if (widget.isFirstRun) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_started', true);
    }
    if (!mounted) return;
    if (!widget.isFirstRun) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбери своё дерево'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: scheme.onSurface,
        automaticallyImplyLeading: !widget.isFirstRun,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Разблокируй новые деревья — выполняй привычки или купи в магазине.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurface.withAlpha(160),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: TreeType.values
                  .map(
                    (type) => _TreeCard(
                      type: type,
                      selected: _selected == type,
                      unlocked: provider.isTreeUnlocked(type),
                      goodDays: provider.goodDaysCount,
                      onTap: !_saving && provider.isTreeUnlocked(type)
                          ? () => setState(() => _selected = type)
                          : null,
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: !_saving && provider.isTreeUnlocked(_selected)
                    ? _confirm
                    : null,
                icon: const Icon(Icons.park),
                label: const Text(
                  'Выбрать дерево',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeCard extends StatelessWidget {
  final TreeType type;
  final bool selected, unlocked;
  final int goodDays;
  final VoidCallback? onTap;

  const _TreeCard({
    required this.type,
    required this.selected,
    required this.unlocked,
    required this.goodDays,
    required this.onTap,
  });

  int get _requiredDays => type == TreeType.oak ? 7 : 30;
  int get _coinPrice => type == TreeType.oak ? 100 : 250;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: !unlocked
              ? scheme.surface.withAlpha(80)
              : selected
              ? scheme.primaryContainer.withAlpha(120)
              : scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: !unlocked
                ? scheme.outline.withAlpha(40)
                : selected
                ? scheme.primary
                : scheme.outline.withAlpha(60),
            width: selected ? 2.5 : 1,
          ),
          boxShadow: selected && unlocked
              ? [
                  BoxShadow(
                    color: scheme.primary.withAlpha(60),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // tree preview
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: Stack(
                children: [
                  SizedBox(
                    width: 130,
                    height: 150,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: TreeCanvas(health: 80, treeType: type),
                    ),
                  ),
                  if (!unlocked)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            color: Colors.black.withAlpha(80),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.lock,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '🪙 $_coinPrice',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          type.displayName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: unlocked
                                ? (selected ? scheme.primary : scheme.onSurface)
                                : scheme.onSurface.withAlpha(100),
                          ),
                        ),
                        if (selected && unlocked) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: scheme.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.description,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: scheme.onSurface.withAlpha(unlocked ? 160 : 100),
                      ),
                    ),
                    if (!unlocked) ...[
                      const SizedBox(height: 8),
                      // progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (goodDays / _requiredDays).clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: scheme.outline.withAlpha(30),
                          valueColor: AlwaysStoppedAnimation(
                            Colors.green.shade400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${goodDays.clamp(0, _requiredDays)} / $_requiredDays дней ≥80%',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurface.withAlpha(120),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'или 🪙 $_coinPrice монет в магазине',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.amber.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}
