import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/habit_provider.dart';
import '../services/notification_service.dart';
import '../services/export_service.dart';
import '../services/storage_service.dart';
import 'tree_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifEnabled = false;
  TimeOfDay _notifTime = const TimeOfDay(hour: 20, minute: 0);
  bool _notifLoading = true;
  bool _exporting = false;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    if (NotificationService.isSupported) _loadNotifSettings();
  }

  Future<void> _loadNotifSettings() async {
    final s = StorageService();
    final enabled = await s.loadNotifEnabled();
    final hour = await s.loadNotifHour();
    final minute = await s.loadNotifMinute();
    if (!mounted) return;
    setState(() {
      _notifEnabled = enabled;
      _notifTime = TimeOfDay(hour: hour, minute: minute);
      _notifLoading = false;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Разрешение на уведомления не выдано'),
            ),
          );
        }
        return;
      }
      await NotificationService.scheduleDailyReminder(
        _notifTime.hour,
        _notifTime.minute,
      );
    } else {
      await NotificationService.cancelAll();
    }
    await StorageService().saveNotifSettings(
      enabled: value,
      hour: _notifTime.hour,
      minute: _notifTime.minute,
    );
    if (mounted) setState(() => _notifEnabled = value);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _notifTime,
      helpText: 'Время напоминания',
    );
    if (picked == null || !mounted) return;
    setState(() => _notifTime = picked);
    if (_notifEnabled) {
      await NotificationService.scheduleDailyReminder(
        picked.hour,
        picked.minute,
      );
    }
    await StorageService().saveNotifSettings(
      enabled: _notifEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    final data = context.read<HabitProvider>().exportAll();
    final ok = await ExportService.exportData(data);
    if (!mounted) return;
    setState(() => _exporting = false);
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ошибка при экспорте')));
    }
  }

  Future<void> _import() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Импорт данных'),
        content: const Text(
          'Текущие данные будут заменены данными из файла. Продолжить?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Импортировать'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _importing = true);
    final data = await ExportService.importData();
    if (!mounted) return;
    if (data == null) {
      setState(() => _importing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Файл не выбран или повреждён')),
      );
      return;
    }
    final ok = await context.read<HabitProvider>().importAll(data);
    if (!mounted) return;
    setState(() => _importing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '✅ Данные восстановлены' : '❌ Ошибка импорта'),
        backgroundColor: ok ? Colors.green.shade700 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Сбросить прогресс?'),
        content: const Text(
          'Все привычки, история и здоровье дерева будут удалены. Это нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Сбросить',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<HabitProvider>().resetAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: scheme.onSurface,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Внешний вид ────────────────────────────────
          _SectionHeader(title: 'Внешний вид'),
          _ThemeSelector(current: themeProvider.mode),
          const SizedBox(height: 12),
          const _SoundToggleTile(),
          const SizedBox(height: 24),

          // ── Дерево ─────────────────────────────────────
          _SectionHeader(title: 'Дерево'),
          _SettingsTile(
            icon: Icons.park_outlined,
            title: 'Сменить дерево',
            subtitle: 'Выбрать другой вид',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TreeSelectionScreen()),
            ),
          ),
          const SizedBox(height: 24),

          // ── Режим отдыха ───────────────────────────────
          _SectionHeader(title: 'Режим отдыха'),
          const _RestModeCard(),
          const SizedBox(height: 24),

          // ── Уведомления ────────────────────────────────
          _SectionHeader(title: 'Уведомления'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outline.withAlpha(60)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: scheme.primary,
                  ),
                  title: const Text('Ежедневное напоминание'),
                  subtitle: Text(
                    NotificationService.isSupported
                        ? 'Напоминать отметить привычки'
                        : 'Доступно в приложении для Android и iOS',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: !NotificationService.isSupported
                      ? const Switch(value: false, onChanged: null)
                      : _notifLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Switch(
                          value: _notifEnabled,
                          onChanged: _toggleNotifications,
                          activeThumbColor: scheme.primary,
                        ),
                ),
                if (_notifEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.access_time, color: scheme.primary),
                    title: const Text('Время напоминания'),
                    subtitle: Text(
                      NotificationService.formatTime(_notifTime),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickTime,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Данные ─────────────────────────────────────
          _SectionHeader(title: 'Данные'),
          _SettingsTile(
            icon: Icons.upload_outlined,
            title: 'Экспорт',
            subtitle: 'Сохранить все данные в файл',
            onTap: _exporting ? null : _export,
            trailing: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.download_outlined,
            title: 'Импорт',
            subtitle: 'Восстановить данные из файла',
            onTap: _importing ? null : _import,
            trailing: _importing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.delete_forever_outlined,
            iconColor: Colors.redAccent,
            title: 'Сбросить прогресс',
            subtitle: 'Удалить все привычки и историю',
            onTap: () => _confirmReset(context),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Tree Habit App v1.0',
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurface.withAlpha(80),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Theme selector ────────────────────────────────────────────────────────────

class _ThemeSelector extends StatelessWidget {
  final AppThemeMode current;
  const _ThemeSelector({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ThemeChip(
          mode: AppThemeMode.light,
          label: 'Светлая',
          bgColor: const Color(0xFFF4FAF2),
          textColor: Colors.black87,
          current: current,
        ),
        const SizedBox(width: 10),
        _ThemeChip(
          mode: AppThemeMode.green,
          label: 'Зелёная',
          bgColor: const Color(0xFF1A2318),
          textColor: const Color(0xFFD6EAD6),
          current: current,
        ),
        const SizedBox(width: 10),
        _ThemeChip(
          mode: AppThemeMode.dark,
          label: 'Тёмная',
          bgColor: const Color(0xFF121212),
          textColor: const Color(0xFFEAEAEA),
          current: current,
        ),
      ],
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final AppThemeMode mode, current;
  final String label;
  final Color bgColor, textColor;
  const _ThemeChip({
    required this.mode,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final selected = current == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<ThemeProvider>().setMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 60,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha(80),
                      blurRadius: 8,
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected)
                Icon(
                  Icons.check_circle,
                  size: 14,
                  color: Theme.of(context).colorScheme.primary,
                ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared UI components ──────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title, subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outline.withAlpha(60)),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? scheme.primary),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ── Sound / haptic toggle ─────────────────────────────────────────────────────

class _SoundToggleTile extends StatelessWidget {
  const _SoundToggleTile();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outline.withAlpha(60)),
      ),
      child: ListTile(
        leading: Icon(
          themeProvider.soundEnabled
              ? Icons.vibration
              : Icons.vibration_outlined,
          color: scheme.primary,
        ),
        title: const Text('Отклик при отметке'),
        subtitle: const Text(
          'Тактильный отклик при отметке привычки',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: Switch(
          value: themeProvider.soundEnabled,
          onChanged: (v) => themeProvider.setSoundEnabled(v),
          activeThumbColor: scheme.primary,
        ),
      ),
    );
  }
}

// ── Rest mode card ────────────────────────────────────────────────────────────

class _RestModeCard extends StatelessWidget {
  const _RestModeCard();

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isActive = provider.isRestMode;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive
              ? Colors.orange.withAlpha(120)
              : scheme.outline.withAlpha(60),
        ),
      ),
      color: isActive ? Colors.orange.withAlpha(20) : null,
      child: ListTile(
        leading: Icon(
          isActive ? Icons.beach_access : Icons.beach_access_outlined,
          color: isActive ? Colors.orange.shade700 : scheme.primary,
        ),
        title: Text(isActive ? 'Режим отдыха активен' : 'Режим отдыха'),
        subtitle: Text(
          isActive
              ? 'Без штрафов до ${_fmt(provider.restModeEnd!)}\nПривычки можно пропускать без потери прогресса.'
              : '7 дней без штрафов — для отпуска или болезни.',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: isActive,
        trailing: Switch(
          value: isActive,
          onChanged: (_) => provider.toggleRestMode(),
          activeThumbColor: Colors.orange.shade700,
        ),
      ),
    );
  }
}
