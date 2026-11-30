import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_item.dart';
import '../models/tree_type.dart';
import '../providers/habit_provider.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Магазин'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: scheme.onSurface,
        automaticallyImplyLeading: false,
        actions: [
          // coin balance chip
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _CoinBadge(coins: provider.coins, large: true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // unlock progress info
          _UnlockProgress(provider: provider),
          const SizedBox(height: 20),

          Text('Предметы',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: scheme.onSurface)),
          const SizedBox(height: 10),

          ...ShopItem.catalog.map((item) =>
              _ShopTile(item: item, provider: provider)),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withAlpha(60),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Как зарабатывать монеты',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface)),
                const SizedBox(height: 8),
                _EarnRow('⭐', 'Идеальный день (100%)', '+15 монет'),
                _EarnRow('✅', 'Хороший день (≥80%)', '+10 монет'),
                _EarnRow('🌿', 'Средний день (50–79%)', '+5 монет'),
                _EarnRow('🔥', 'Каждые 7 дней серии', '+10 монет'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockProgress extends StatelessWidget {
  final HabitProvider provider;
  const _UnlockProgress({required this.provider});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final good = provider.goodDaysCount;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outline.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Прогресс разблокировки',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: scheme.onSurface)),
          const SizedBox(height: 10),
          _UnlockRow(
            emoji: '🌳',
            label: 'Дуб',
            current: good,
            target: 7,
            unlocked: provider.isTreeUnlocked(TreeType.oak),
          ),
          const SizedBox(height: 8),
          _UnlockRow(
            emoji: '🌸',
            label: 'Жакаранда',
            current: good,
            target: 30,
            unlocked: provider.isTreeUnlocked(TreeType.jacaranda),
          ),
          const SizedBox(height: 8),
          Text(
            'Дней с результатом ≥80%: $good',
            style: TextStyle(
                fontSize: 12, color: scheme.onSurface.withAlpha(150)),
          ),
        ],
      ),
    );
  }
}

class _UnlockRow extends StatelessWidget {
  final String emoji, label;
  final int current, target;
  final bool unlocked;
  const _UnlockRow({
    required this.emoji, required this.label,
    required this.current, required this.target, required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (current / target).clamp(0.0, 1.0);

    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 13, color: scheme.onSurface)),
                  const Spacer(),
                  if (unlocked)
                    Icon(Icons.check_circle,
                        size: 14, color: Colors.green.shade500)
                  else
                    Text('$current / $target дн.',
                        style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurface.withAlpha(150))),
                ],
              ),
              if (!unlocked) ...[
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: scheme.outline.withAlpha(30),
                    valueColor: AlwaysStoppedAnimation(
                        progress >= 1.0
                            ? Colors.green.shade500
                            : scheme.primary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ShopTile extends StatelessWidget {
  final ShopItem item;
  final HabitProvider provider;
  const _ShopTile({required this.item, required this.provider});

  bool get _alreadyOwned {
    if (item.id == ShopItemId.unlockOak) {
      return provider.isTreeUnlocked(TreeType.oak);
    }
    if (item.id == ShopItemId.unlockJacaranda) {
      return provider.isTreeUnlocked(TreeType.jacaranda);
    }
    return false;
  }

  Future<void> _buy(BuildContext context) async {
    final error = await provider.buyItem(item);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Text(item.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text('${item.title} применено!'),
        ]),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canAfford = provider.coins >= item.price;
    final owned = _alreadyOwned;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outline.withAlpha(50)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withAlpha(80),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(item.emoji,
              style: const TextStyle(fontSize: 22)),
        ),
        title: Text(item.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(item.description,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: owned
            ? Icon(Icons.check_circle,
                color: Colors.green.shade500, size: 28)
            : FilledButton(
                onPressed: canAfford ? () => _buy(context) : null,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      canAfford ? scheme.primary : scheme.outline.withAlpha(60),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🪙',
                        style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text('${item.price}',
                        style: TextStyle(
                            color: canAfford
                                ? scheme.onPrimary
                                : scheme.onSurface.withAlpha(120))),
                  ],
                ),
              ),
      ),
    );
  }
}

class _EarnRow extends StatelessWidget {
  final String emoji, label, reward;
  const _EarnRow(this.emoji, this.label, this.reward);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha(170)))),
          Text(reward,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber.shade700)),
        ],
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  final int coins;
  final bool large;
  const _CoinBadge({required this.coins, this.large = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 12 : 8, vertical: large ? 6 : 4),
      decoration: BoxDecoration(
        color: Colors.amber.shade700.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade700.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            '$coins',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: large ? 15 : 12,
                color: Colors.amber.shade800),
          ),
        ],
      ),
    );
  }
}
