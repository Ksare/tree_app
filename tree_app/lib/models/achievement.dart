class Achievement {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    this.unlocked = false,
    this.unlockedAt,
  });

  Achievement copyWith({bool? unlocked, DateTime? unlockedAt}) => Achievement(
        id: id,
        emoji: emoji,
        title: title,
        description: description,
        unlocked: unlocked ?? this.unlocked,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        emoji: json['emoji'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        unlocked: json['unlocked'] as bool? ?? false,
        unlockedAt: json['unlockedAt'] != null
            ? DateTime.parse(json['unlockedAt'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'emoji': emoji,
        'title': title,
        'description': description,
        'unlocked': unlocked,
        'unlockedAt': unlockedAt?.toIso8601String(),
      };

  // ── Full list of all achievements in the game ──────────────────────────────
  static List<Achievement> get all => [
        const Achievement(
          id: 'first_day',
          emoji: '🌱',
          title: 'Первые шаги',
          description: 'Завершить первый день',
        ),
        const Achievement(
          id: 'streak_7',
          emoji: '🔥',
          title: 'Неделя силы',
          description: '7 дней подряд',
        ),
        const Achievement(
          id: 'streak_30',
          emoji: '💪',
          title: 'Месяц',
          description: '30 дней подряд',
        ),
        const Achievement(
          id: 'streak_100',
          emoji: '🏆',
          title: 'Легенда',
          description: '100 дней подряд',
        ),
        const Achievement(
          id: 'perfect_day',
          emoji: '⭐',
          title: 'Идеальный день',
          description: 'Выполнить 100% привычек за один день',
        ),
        const Achievement(
          id: 'legendary_tree',
          emoji: '👑',
          title: 'Великое дерево',
          description: 'Довести здоровье дерева до 86%+',
        ),
        const Achievement(
          id: 'resurrection',
          emoji: '💀',
          title: 'Возрождение',
          description: 'Восстановить дерево с ≤10% до ≥50% здоровья',
        ),
        const Achievement(
          id: 'collector',
          emoji: '📚',
          title: 'Коллекционер',
          description: 'Добавить 7 и более привычек',
        ),
      ];
}
