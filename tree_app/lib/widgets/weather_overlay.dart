import 'dart:math';
import 'package:flutter/material.dart';
import '../models/season.dart';

class WeatherOverlay extends StatefulWidget {
  final WeatherType weather;
  const WeatherOverlay({super.key, required this.weather});

  @override
  State<WeatherOverlay> createState() => _WeatherOverlayState();
}

class _WeatherOverlayState extends State<WeatherOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Drop> _drops;
  final Random _rng = Random(42);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _drops = _buildDrops();
  }

  @override
  void didUpdateWidget(WeatherOverlay old) {
    super.didUpdateWidget(old);
    if (old.weather != widget.weather) {
      _drops = _buildDrops();
    }
  }

  List<_Drop> _buildDrops() {
    if (widget.weather == WeatherType.sunny ||
        widget.weather == WeatherType.cloudy) {
      return [];
    }
    final count = widget.weather == WeatherType.snowy ? 40 : 60;
    return List.generate(
        count, (i) => _Drop.random(_rng, widget.weather));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.weather == WeatherType.sunny) {
      return const _SunRays();
    }
    if (widget.weather == WeatherType.cloudy) {
      return const _CloudsWidget();
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        for (final d in _drops) {
          d.tick();
          if (d.isDead) d.reset(_rng, widget.weather);
        }
        return CustomPaint(
          painter: _DropPainter(drops: _drops, weather: widget.weather),
          size: Size.infinite,
        );
      },
    );
  }
}

// ── Sun rays ──────────────────────────────────────────────────────────────────

class _SunRays extends StatefulWidget {
  const _SunRays();
  @override
  State<_SunRays> createState() => _SunRaysState();
}

class _SunRaysState extends State<_SunRays>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => CustomPaint(
        painter: _SunPainter(t: _c.value),
        size: Size.infinite,
      ),
    );
  }
}

class _SunPainter extends CustomPainter {
  final double t;
  _SunPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.82, size.height * 0.12);
    // outer glow — simple concentric circles instead of expensive MaskFilter.blur
    canvas.drawCircle(center, 36, Paint()..color = const Color(0xFFFFEB3B).withAlpha(25));
    canvas.drawCircle(center, 28, Paint()..color = const Color(0xFFFFEB3B).withAlpha(40));
    // sun circle
    canvas.drawCircle(
        center, 18, Paint()..color = const Color(0xFFFFD54F).withAlpha(180));
    // rays
    final rp = Paint()
      ..color = const Color(0xFFFFEE58).withAlpha(100)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4 + t * pi * 0.5;
      canvas.drawLine(
        Offset(center.dx + cos(angle) * 24, center.dy + sin(angle) * 24),
        Offset(center.dx + cos(angle) * 36, center.dy + sin(angle) * 36),
        rp,
      );
    }
  }

  @override
  bool shouldRepaint(_SunPainter old) => old.t != t;
}

// ── Clouds ────────────────────────────────────────────────────────────────────

class _CloudsWidget extends StatelessWidget {
  const _CloudsWidget();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CloudPainter(),
      size: Size.infinite,
    );
  }
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withAlpha(80);
    _drawCloud(canvas, p, size.width * 0.2, size.height * 0.08, 40);
    _drawCloud(canvas, p, size.width * 0.65, size.height * 0.05, 55);
    _drawCloud(canvas, p, size.width * 0.85, size.height * 0.12, 35);
  }

  void _drawCloud(Canvas canvas, Paint p, double x, double y, double r) {
    canvas.drawCircle(Offset(x, y), r, p);
    canvas.drawCircle(Offset(x + r * 0.7, y - r * 0.2), r * 0.75, p);
    canvas.drawCircle(Offset(x - r * 0.6, y - r * 0.1), r * 0.65, p);
    canvas.drawCircle(Offset(x + r * 1.3, y + r * 0.1), r * 0.6, p);
  }

  @override
  bool shouldRepaint(_CloudPainter old) => false;
}

// ── Rain / Snow drops ─────────────────────────────────────────────────────────

class _Drop {
  double x, y, speed, size, opacity;
  bool isDead = false;

  _Drop({
    required this.x, required this.y,
    required this.speed, required this.size, required this.opacity,
  });

  factory _Drop.random(Random rng, WeatherType type) => _Drop(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        speed: type == WeatherType.snowy
            ? 0.002 + rng.nextDouble() * 0.002
            : 0.008 + rng.nextDouble() * 0.006,
        size: type == WeatherType.snowy
            ? 2 + rng.nextDouble() * 3
            : 1 + rng.nextDouble() * 1.5,
        opacity: 0.4 + rng.nextDouble() * 0.4,
      );

  void tick() {
    y += speed;
    if (y > 1.05) isDead = true;
  }

  void reset(Random rng, WeatherType type) {
    final d = _Drop.random(rng, type);
    x = d.x; y = -0.05; speed = d.speed; size = d.size; opacity = d.opacity;
    isDead = false;
  }
}

class _DropPainter extends CustomPainter {
  final List<_Drop> drops;
  final WeatherType weather;

  _DropPainter({required this.drops, required this.weather});

  @override
  void paint(Canvas canvas, Size size) {
    final isSnow = weather == WeatherType.snowy;
    for (final d in drops) {
      final p = Paint()
        ..color = (isSnow ? Colors.white : const Color(0xFF90CAF9))
            .withAlpha((d.opacity * 200).toInt());
      final cx = d.x * size.width;
      final cy = d.y * size.height;
      if (isSnow) {
        canvas.drawCircle(Offset(cx, cy), d.size, p);
      } else {
        canvas.drawLine(
          Offset(cx, cy),
          Offset(cx - 1, cy + d.size * 6),
          p..strokeWidth = d.size,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DropPainter old) => true;
}
