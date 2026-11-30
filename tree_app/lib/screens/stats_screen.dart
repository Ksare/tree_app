import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../models/day_record.dart';
import '../theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HabitProvider>().history;
    final mode = context.watch<ThemeProvider>().mode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        automaticallyImplyLeading: false,
      ),
      body: history.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'История пока пуста.\nНажми "Следующий день" чтобы записать первый день.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                _SummaryCard(history: history, mode: mode),
                const SizedBox(height: 16),
                _HealthChart(history: history),
                const SizedBox(height: 16),
                _HeatMap(history: history),
                const SizedBox(height: 16),
                _BestHabitCard(history: history),
                const SizedBox(height: 16),
                _SectionHeader(title: 'История дней'),
                ...List.generate(history.length, (i) {
                  final record = history[history.length - 1 - i];
                  return _DayTile(record: record);
                }),
              ],
            ),
    );
  }
}

// ── Summary ────────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final List<DayRecord> history;
  final AppThemeMode mode;
  const _SummaryCard({required this.history, required this.mode});

  @override
  Widget build(BuildContext context) {
    final bestStreak =
        history.map((r) => r.streak).reduce((a, b) => a > b ? a : b);
    final avgProgress =
        history.map((r) => r.progress).reduce((a, b) => a + b) /
            history.length;
    final bestHealth =
        history.map((r) => r.health).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(mode),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCell(label: 'Дней', value: '${history.length}',
              icon: Icons.calendar_today),
          _StatCell(label: 'Лучш. серия', value: '$bestStreak',
              icon: Icons.local_fire_department),
          _StatCell(label: 'Ср. прогресс',
              value: '${(avgProgress * 100).toInt()}%',
              icon: Icons.trending_up),
          _StatCell(label: 'Макс. здор.', value: '$bestHealth%',
              icon: Icons.favorite),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _StatCell(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.green.shade400),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: onSurface)),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: onSurface.withAlpha(160))),
      ],
    );
  }
}

// ── Health line chart ─────────────────────────────────────────────────────────

class _HealthChart extends StatelessWidget {
  final List<DayRecord> history;
  const _HealthChart({required this.history});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last30 = history.length > 30
        ? history.sublist(history.length - 30)
        : history;

    final spots = last30.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.health.toDouble());
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: scheme.outline.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('График здоровья дерева',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface)),
          const SizedBox(height: 4),
          Text('Последние ${last30.length} дней',
              style: TextStyle(
                  fontSize: 12, color: scheme.onSurface.withAlpha(130))),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: scheme.outline.withAlpha(30),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 25,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()}',
                        style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurface.withAlpha(130)),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.green,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: spots.length <= 10,
                      getDotPainter: (spot, pct, bar, idx) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: Colors.green,
                        strokeWidth: 0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.green.withAlpha(80),
                          Colors.green.withAlpha(0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Monthly calendar activity ─────────────────────────────────────────────────

class _HeatMap extends StatefulWidget {
  final List<DayRecord> history;
  const _HeatMap({required this.history});

  @override
  State<_HeatMap> createState() => _HeatMapState();
}

class _HeatMapState extends State<_HeatMap> {
  late DateTime _month; // year+month currently shown

  static const _dayLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  static const _monthNames = [
    'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
    'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _prev() => setState(
      () => _month = DateTime(_month.year, _month.month - 1));
  void _next() {
    final now = DateTime.now();
    final next = DateTime(_month.year, _month.month + 1);
    if (!next.isAfter(DateTime(now.year, now.month))) {
      setState(() => _month = next);
    }
  }

  String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // date → progress map
    final Map<String, double> dateMap = {};
    for (final r in widget.history) {
      dateMap[_key(r.date)] = r.progress;
    }

    // first day of month and how many days
    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth =
        DateTime(_month.year, _month.month + 1, 0).day;
    // weekday of first day (1=Mon … 7=Sun)
    final startWeekday = firstDay.weekday; // 1–7
    // empty cells before day 1
    final leadingEmpty = startWeekday - 1;

    final isCurrentMonth =
        _month.year == now.year && _month.month == now.month;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline.withAlpha(40)),
      ),
      child: Column(
        children: [
          // header: month name + navigation
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_monthNames[_month.month - 1]} ${_month.year}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: scheme.onSurface),
                ),
              ),
              SizedBox(
                width: 30, height: 30,
                child: IconButton(
                  icon: const Icon(Icons.chevron_left, size: 18),
                  onPressed: _prev,
                  padding: EdgeInsets.zero,
                  color: scheme.onSurface,
                ),
              ),
              SizedBox(
                width: 30, height: 30,
                child: IconButton(
                  icon: Icon(Icons.chevron_right, size: 18,
                      color: isCurrentMonth
                          ? scheme.onSurface.withAlpha(50)
                          : scheme.onSurface),
                  onPressed: isCurrentMonth ? null : _next,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // day-of-week headers
          Row(
            children: _dayLabels
                .map((d) => Expanded(
                      child: Text(d,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface.withAlpha(130))),
                    ))
                .toList(),
          ),
          const SizedBox(height: 3),

          // calendar grid — rows of fixed height 28px
          Builder(builder: (context) {
            // flatten all cells (leading empty + days) into a list
            final total = leadingEmpty + daysInMonth;
            final rowCount = (total / 7).ceil();
            return Column(
              children: List.generate(rowCount, (week) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: List.generate(7, (col) {
                      final idx = week * 7 + col;
                      if (idx < leadingEmpty || idx >= total) {
                        return const Expanded(child: SizedBox(height: 28));
                      }
                      final day = idx - leadingEmpty + 1;
                      final date =
                          DateTime(_month.year, _month.month, day);
                      final isFuture = date.isAfter(today);
                      final isToday = date == today;
                      final progress =
                          isFuture ? null : dateMap[_key(date)];
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: _CalendarDay(
                            day: day,
                            progress: progress,
                            isToday: isToday,
                            isFuture: isFuture,
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            );
          }),

          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(
                  color: scheme.outline.withAlpha(40), label: 'Нет'),
              const SizedBox(width: 8),
              _LegendItem(color: Colors.red.shade300, label: '<50%'),
              const SizedBox(width: 8),
              _LegendItem(color: Colors.orange.shade400, label: '50–79%'),
              const SizedBox(width: 8),
              _LegendItem(color: Colors.green.shade500, label: '≥80%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final double? progress;
  final bool isToday;
  final bool isFuture;

  const _CalendarDay({
    required this.day,
    required this.progress,
    required this.isToday,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Color bgColor;
    Color textColor;
    if (isToday) {
      bgColor = scheme.primary;
      textColor = scheme.onPrimary;
    } else if (isFuture || progress == null) {
      bgColor = scheme.outline.withAlpha(25);
      textColor = scheme.onSurface.withAlpha(isFuture ? 50 : 160);
    } else if (progress! >= 0.8) {
      bgColor = Colors.green.shade500;
      textColor = Colors.white;
    } else if (progress! >= 0.5) {
      bgColor = Colors.orange.shade400;
      textColor = Colors.white;
    } else {
      bgColor = Colors.red.shade300;
      textColor = Colors.white;
    }

    return SizedBox(
      height: 28,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.center,
        child: Text(
          '$day',
          style: TextStyle(
              fontSize: 10,
              fontWeight: isToday ? FontWeight.bold : FontWeight.w400,
              color: textColor),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurface.withAlpha(160))),
      ],
    );
  }
}

// ── Best habit ────────────────────────────────────────────────────────────────

class _BestHabitCard extends StatelessWidget {
  final List<DayRecord> history;
  const _BestHabitCard({required this.history});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final stats = provider.habitStats;
    if (stats.isEmpty) return const SizedBox.shrink();

    final sorted = stats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sorted.take(3).toList();
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Лучшие привычки',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: scheme.onSurface)),
          const SizedBox(height: 12),
          ...top3.asMap().entries.map((e) {
            final medal = ['🥇', '🥈', '🥉'][e.key];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Text(medal, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(e.value.key,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  Text('${e.value.value}×',
                      style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Day tile ──────────────────────────────────────────────────────────────────

class _DayTile extends StatelessWidget {
  final DayRecord record;
  const _DayTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final pct = (record.progress * 100).toInt();
    final color = record.progress >= 0.8
        ? Colors.green
        : record.progress >= 0.5
            ? Colors.orange
            : Colors.redAccent;
    final date = record.date;
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(40),
          child: Text('$pct%',
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.bold)),
        ),
        title: Text(dateStr),
        subtitle: Text(
            'Серия: ${record.streak} дн.  •  Здоровье: ${record.health}%'),
        trailing: Icon(
          record.progress >= 0.8
              ? Icons.sentiment_very_satisfied
              : record.progress >= 0.5
                  ? Icons.sentiment_neutral
                  : Icons.sentiment_dissatisfied,
          color: color,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface)),
      );
}
