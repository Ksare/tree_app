class DayRecord {
  final DateTime date;
  final int health;
  final int streak;
  final double progress;

  const DayRecord({
    required this.date,
    required this.health,
    required this.streak,
    required this.progress,
  });

  factory DayRecord.fromJson(Map<String, dynamic> json) => DayRecord(
        date: DateTime.parse(json['date'] as String),
        health: json['health'] as int,
        streak: json['streak'] as int,
        progress: (json['progress'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'health': health,
        'streak': streak,
        'progress': progress,
      };
}
