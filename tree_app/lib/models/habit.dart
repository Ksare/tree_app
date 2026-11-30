import 'habit_category.dart';

class Habit {
  final String id;
  final String title;
  final bool done;
  final HabitCategory category;
  final int? targetCount;
  final int currentCount;
  final String note;

  const Habit({
    required this.id,
    required this.title,
    this.done = false,
    this.category = HabitCategory.other,
    this.targetCount,
    this.currentCount = 0,
    this.note = '',
  });

  bool get isCounter => targetCount != null;
  bool get isCounterDone => isCounter && currentCount >= (targetCount ?? 1);
  bool get effectiveDone => isCounter ? isCounterDone : done;

  factory Habit.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String?;
    final category = catName != null
        ? HabitCategory.values.firstWhere(
            (e) => e.name == catName,
            orElse: () => HabitCategory.other,
          )
        : HabitCategory.other;

    return Habit(
      id: json['id'] as String? ?? json['title'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
      category: category,
      targetCount: json['targetCount'] as int?,
      currentCount: json['currentCount'] as int? ?? 0,
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'category': category.name,
        'targetCount': targetCount,
        'currentCount': currentCount,
        'note': note,
      };

  Habit copyWith({
    String? title,
    bool? done,
    HabitCategory? category,
    int? targetCount,
    int? currentCount,
    String? note,
    bool clearTargetCount = false,
    bool clearNote = false,
  }) =>
      Habit(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
        category: category ?? this.category,
        targetCount: clearTargetCount ? null : (targetCount ?? this.targetCount),
        currentCount: currentCount ?? this.currentCount,
        note: clearNote ? '' : (note ?? this.note),
      );
}
