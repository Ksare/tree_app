import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tree_type.dart';
import '../models/season.dart';

class TreeCanvas extends StatefulWidget {
  final int health;
  final TreeType treeType;
  final Season? season; // null = auto-detect

  const TreeCanvas({
    super.key,
    required this.health,
    required this.treeType,
    this.season,
  });

  @override
  State<TreeCanvas> createState() => _TreeCanvasState();
}

class _TreeCanvasState extends State<TreeCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _rng = Random(7);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _spawnParticles();
  }

  Season get _season => widget.season ?? SeasonInfo.current();

  @override
  void didUpdateWidget(TreeCanvas old) {
    super.didUpdateWidget(old);
    if (old.health != widget.health || old.treeType != widget.treeType) {
      _particles.clear();
      _spawnParticles();
    }
  }

  void _spawnParticles() {
    final count = widget.health <= 30
        ? 10
        : widget.health >= 86
            ? 14
            : 0;
    for (int i = 0; i < count; i++) {
      final p = _Particle.spawn(_rng, widget.health, widget.treeType);
      p.y = _rng.nextDouble() * 220;
      _particles.add(p);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        for (final p in _particles) {
          p.tick(_rng);
          if (p.isDead) p.respawn(_rng, widget.health, widget.treeType);
        }
        return CustomPaint(
          painter: _TreePainter(
            health: widget.health,
            treeType: widget.treeType,
            season: _season,
            t: _controller.value,
            particles: _particles,
          ),
          size: const Size(220, 250),
        );
      },
    );
  }
}

// ─── Particle ─────────────────────────────────────────────────────────────────

class _Particle {
  double x, y, vx, vy, size, opacity, rotation, rotSpeed;
  bool isDead = false;
  Color color;

  _Particle({
    required this.x, required this.y,
    required this.vx, required this.vy,
    required this.size, required this.opacity,
    required this.rotation, required this.rotSpeed,
    required this.color,
  });

  factory _Particle.spawn(Random rng, int health, TreeType type) {
    final bloom = health >= 86;
    Color c;
    if (bloom) {
      if (type == TreeType.jacaranda) {
        c = Color.fromRGBO(170 + rng.nextInt(40), 120 + rng.nextInt(40), 220 + rng.nextInt(35), 1);
      } else {
        c = Color.fromRGBO(255, 190 + rng.nextInt(50), 200 + rng.nextInt(40), 1);
      }
    } else {
      c = Color.fromRGBO(130 + rng.nextInt(50), 80 + rng.nextInt(30), 20, 1);
    }
    return _Particle(
      x: 50 + rng.nextDouble() * 120,
      y: 20 + rng.nextDouble() * 100,
      vx: (rng.nextDouble() - 0.5) * 0.7,
      vy: 0.45 + rng.nextDouble() * 0.5,
      size: bloom ? 3.5 + rng.nextDouble() * 3 : 2 + rng.nextDouble() * 2,
      opacity: 0.5 + rng.nextDouble() * 0.5,
      rotation: rng.nextDouble() * 2 * pi,
      rotSpeed: (rng.nextDouble() - 0.5) * 0.07,
      color: c,
    );
  }

  void tick(Random rng) {
    x += vx + (rng.nextDouble() - 0.5) * 0.2;
    y += vy;
    rotation += rotSpeed;
    if (y > 260) isDead = true;
  }

  void respawn(Random rng, int health, TreeType type) {
    final p = _Particle.spawn(rng, health, type);
    x = p.x; y = -6; vx = p.vx; vy = p.vy;
    size = p.size; opacity = p.opacity;
    rotation = p.rotation; rotSpeed = p.rotSpeed;
    color = p.color; isDead = false;
  }
}

// ─── Painter ──────────────────────────────────────────────────────────────────

class _TreePainter extends CustomPainter {
  final int health;
  final TreeType treeType;
  final Season season;
  final double t;
  final List<_Particle> particles;

  _TreePainter({
    required this.health,
    required this.treeType,
    required this.season,
    required this.t,
    required this.particles,
  });

  // Season tints leaf colors
  Color _tintForSeason(Color base) {
    switch (season) {
      case Season.spring:
        return Color.lerp(base, const Color(0xFF80FF80), 0.15)!;
      case Season.summer:
        return base;
      case Season.autumn:
        return Color.lerp(base, const Color(0xFFFF8C00), 0.40)!;
      case Season.winter:
        return Color.lerp(base, const Color(0xFFB0C4DE), 0.35)!;
    }
  }

  double get _swayAngle => sin(t * 2 * pi) * _maxAngle;

  double get _maxAngle {
    if (health <= 10) return 0;
    if (health <= 30) return 0.03;
    if (health <= 60) return 0.05;
    if (health <= 85) return 0.07;
    return 0.08;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final base = size.height - 8;

    canvas.save();
    canvas.translate(cx, base);
    canvas.rotate(_swayAngle);
    canvas.translate(-cx, -base);

    switch (treeType) {
      case TreeType.pine:
        _drawPine(canvas, cx, base);
      case TreeType.oak:
        _drawOak(canvas, cx, base);
      case TreeType.jacaranda:
        _drawJacaranda(canvas, cx, base);
    }

    canvas.restore();
    _drawParticles(canvas);
  }

  // ══════════════════════════════════════════════════════
  //  PINE  (ёлка — треугольные слои)
  // ══════════════════════════════════════════════════════

  void _drawPine(Canvas canvas, double cx, double base) {
    if (health <= 10) {
      _drawDeadPine(canvas, cx, base);
      return;
    }

    _drawTrunkRect(canvas, cx, base, height: 140, w: 5,
        color: const Color(0xFF5C3D1A));

    late List<_PineLayer> layers;
    late Color mainC, shadow, highlightC;

    if (health <= 30) {
      layers = [
        _PineLayer(52, 48, 16), _PineLayer(38, 42, 52),
        _PineLayer(26, 36, 82), _PineLayer(16, 28, 108),
      ];
      mainC = const Color(0xFF8B7A28); shadow = const Color(0xFF6B5A18);
      highlightC = const Color(0xFFAA9A48);
    } else if (health <= 60) {
      layers = [
        _PineLayer(58, 52, 16), _PineLayer(44, 46, 52),
        _PineLayer(32, 40, 86), _PineLayer(20, 32, 116),
        _PineLayer(10, 24, 138),
      ];
      mainC = const Color(0xFF4A8C3A); shadow = const Color(0xFF2D6020);
      highlightC = const Color(0xFF68A855);
    } else if (health <= 85) {
      layers = [
        _PineLayer(62, 56, 14), _PineLayer(48, 50, 52),
        _PineLayer(36, 44, 90), _PineLayer(24, 36, 124),
        _PineLayer(13, 26, 150), _PineLayer(6, 18, 168),
      ];
      mainC = const Color(0xFF2E7A26); shadow = const Color(0xFF1A5018);
      highlightC = const Color(0xFF4A9C40);
    } else {
      layers = [
        _PineLayer(64, 58, 12), _PineLayer(50, 52, 50),
        _PineLayer(38, 46, 90), _PineLayer(26, 38, 126),
        _PineLayer(16, 30, 154), _PineLayer(8, 22, 174),
        _PineLayer(3, 14, 188),
      ];
      mainC = const Color(0xFF1E5E18); shadow = const Color(0xFF0F3A0C);
      highlightC = const Color(0xFF3A8030);
    }
    final Color main = _tintForSeason(mainC);
    final Color highlight = _tintForSeason(highlightC);

    for (int i = 0; i < layers.length; i++) {
      final l = layers[i];
      final tip = Offset(cx, base - l.yFromBase - l.height);
      _drawPineLayer(canvas, tip, l.halfW.toDouble(), l.height.toDouble(),
          main, shadow, highlight: highlight,
          bloom: health >= 86, layerIndex: i, t: t);
    }
  }

  void _drawDeadPine(Canvas canvas, double cx, double base) {
    _drawTrunkRect(canvas, cx, base, height: 130, w: 5,
        color: const Color(0xFF5A4030));
    final bp = Paint()
      ..color = const Color(0xFF4A3020)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final trunkTop = base - 130.0;
    final branches = [
      [0.75, -1.0, 36.0, 0.5], [0.55, -1.0, 26.0, 0.3],
      [0.35, -1.0, 18.0, 0.4], [0.65, 1.0, 30.0, 0.45],
      [0.45, 1.0, 22.0, 0.35], [0.25, 1.0, 14.0, 0.3],
    ];
    for (final b in branches) {
      final y = base - (base - trunkTop) * b[0];
      final dir = b[1]; final len = b[2]; final up = b[3];
      final ex = cx + dir * len * cos(up); final ey = y - len * sin(up);
      canvas.drawLine(Offset(cx, y), Offset(ex, ey), bp);
      canvas.drawLine(Offset(ex, ey),
          Offset(ex + dir * len * 0.3, ey - len * 0.3), bp..strokeWidth = 1.5);
    }
  }

  void _drawPineLayer(Canvas canvas, Offset tip, double halfW, double height,
      Color color, Color shadow,
      {Color? highlight, bool bloom = false, int layerIndex = 0, double t = 0}) {
    final bottom = tip.dy + height;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(tip.dx - halfW * 0.55, tip.dy + height * 0.6,
          tip.dx - halfW, bottom)
      ..lineTo(tip.dx + halfW, bottom)
      ..quadraticBezierTo(tip.dx + halfW * 0.55, tip.dy + height * 0.6,
          tip.dx, tip.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    // shadow strip
    final sp = Path()
      ..moveTo(tip.dx - halfW * 0.9, bottom - height * 0.18)
      ..lineTo(tip.dx - halfW, bottom)
      ..lineTo(tip.dx + halfW, bottom)
      ..lineTo(tip.dx + halfW * 0.9, bottom - height * 0.18);
    canvas.drawPath(sp, Paint()..color = shadow.withValues(alpha: 0.45));
    // highlight
    if (highlight != null) {
      final hp = Path()
        ..moveTo(tip.dx, tip.dy)
        ..quadraticBezierTo(tip.dx - halfW * 0.25, tip.dy + height * 0.5,
            tip.dx - halfW * 0.45, bottom)
        ..lineTo(tip.dx - halfW * 0.15, bottom)
        ..quadraticBezierTo(tip.dx - halfW * 0.05, tip.dy + height * 0.5,
            tip.dx, tip.dy)
        ..close();
      canvas.drawPath(hp, Paint()..color = highlight.withValues(alpha: 0.30));
    }
    if (bloom) {
      final dp = Paint()
        ..color = const Color(0xFFFFCCDD).withValues(alpha: 0.9);
      final n = 3 + layerIndex % 2;
      for (int d = 0; d < n; d++) {
        final dx = tip.dx - halfW * 0.6 + (halfW * 1.2 / (n - 1)) * d;
        final dy = bottom - height * 0.22 + sin(t * 2 * pi + d) * 1.5;
        canvas.drawCircle(Offset(dx, dy), 2.5, dp);
      }
    }
  }

  // ══════════════════════════════════════════════════════
  //  OAK  (дуб — округлая крона, толстый ствол)
  // ══════════════════════════════════════════════════════

  void _drawOak(Canvas canvas, double cx, double base) {
    // trunk
    final trunkColor = health <= 10
        ? const Color(0xFF5A4030)
        : const Color(0xFF7A5230);
    final trunkH = health <= 10 ? 110.0 : 105.0;
    _drawOakTrunk(canvas, cx, base, trunkH, trunkColor);

    if (health <= 10) {
      _drawOakBareTop(canvas, cx, base - trunkH);
      return;
    }

    // crown center
    final crownCy = base - trunkH - (health <= 30 ? 36.0 : health <= 60 ? 52.0 : health <= 85 ? 66.0 : 72.0);
    final crownR = health <= 30 ? 38.0 : health <= 60 ? 55.0 : health <= 85 ? 68.0 : 75.0;

    Color leafMain, leafDark, leafLight;
    if (health <= 30) {
      leafMain = const Color(0xFFA08020); leafDark = const Color(0xFF706010);
      leafLight = const Color(0xFFC0A030);
    } else if (health <= 60) {
      leafMain = const Color(0xFF4E9A38); leafDark = const Color(0xFF2E6820);
      leafLight = const Color(0xFF72BC58);
    } else if (health <= 85) {
      leafMain = const Color(0xFF3A8C28); leafDark = const Color(0xFF205818);
      leafLight = const Color(0xFF5AAE44);
    } else {
      leafMain = const Color(0xFF2E7820); leafDark = const Color(0xFF165010);
      leafLight = const Color(0xFF50A83C);
    }
    leafMain = _tintForSeason(leafMain);
    leafLight = _tintForSeason(leafLight);

    _drawOakCrown(canvas, cx, crownCy, crownR, leafMain, leafDark, leafLight,
        bloom: health >= 86, t: t);
  }

  void _drawOakTrunk(Canvas canvas, double cx, double base,
      double height, Color color) {
    final p = Paint()..color = color;
    // main trunk shape — wide at base, narrows toward crown split
    final path = Path()
      ..moveTo(cx - 22, base)
      ..quadraticBezierTo(cx - 20, base - height * 0.5, cx - 10, base - height)
      ..lineTo(cx + 10, base - height)
      ..quadraticBezierTo(cx + 20, base - height * 0.5, cx + 22, base)
      ..close();
    canvas.drawPath(path, p);

    // inner texture lines (bark)
    final lp = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 3; i++) {
      final x = cx - 8 + i * 8.0;
      canvas.drawLine(
        Offset(x, base - height * 0.08),
        Offset(x + (i - 1) * 2, base - height * 0.85),
        lp,
      );
    }

    // visible roots at base
    final rp = Paint()..color = color;
    for (int side in [-1, 1]) {
      final rPath = Path()
        ..moveTo(cx + side * 10, base - 12)
        ..quadraticBezierTo(
            cx + side * 28, base - 6, cx + side * 36, base)
        ..lineTo(cx + side * 28, base)
        ..quadraticBezierTo(cx + side * 20, base - 2, cx + side * 10, base - 6)
        ..close();
      canvas.drawPath(rPath, rp);
    }
  }

  void _drawOakBareTop(Canvas canvas, double cx, double topY) {
    final bp = Paint()
      ..color = const Color(0xFF4A3020)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // main fork
    canvas.drawLine(Offset(cx, topY), Offset(cx - 20, topY - 30), bp);
    canvas.drawLine(Offset(cx, topY), Offset(cx + 18, topY - 28), bp);
    // secondary branches
    canvas.drawLine(Offset(cx - 20, topY - 30), Offset(cx - 36, topY - 55), bp..strokeWidth = 2);
    canvas.drawLine(Offset(cx - 20, topY - 30), Offset(cx - 10, topY - 52), bp..strokeWidth = 2);
    canvas.drawLine(Offset(cx + 18, topY - 28), Offset(cx + 34, topY - 52), bp..strokeWidth = 2);
    canvas.drawLine(Offset(cx + 18, topY - 28), Offset(cx + 8, topY - 50), bp..strokeWidth = 2);
  }

  void _drawOakCrown(Canvas canvas, double cx, double cy, double r,
      Color main, Color dark, Color light,
      {bool bloom = false, double t = 0}) {
    final mp = Paint()..color = main..style = PaintingStyle.fill;
    final dp = Paint()..color = dark..style = PaintingStyle.fill;
    final lp = Paint()..color = light..style = PaintingStyle.fill;

    // large base blob
    canvas.drawCircle(Offset(cx, cy), r, mp);

    // blob clusters around the crown perimeter for fluffy look
    final blobs = [
      [-0.8, -0.5, 0.60], [0.8, -0.5, 0.58], [-0.5, -0.75, 0.52],
      [0.5, -0.75, 0.50], [0.0, -0.9, 0.50], [-1.0, 0.0, 0.48],
      [1.0, 0.0, 0.46], [-0.7, 0.35, 0.42], [0.7, 0.35, 0.40],
    ];
    for (final b in blobs) {
      canvas.drawCircle(
          Offset(cx + b[0] * r, cy + b[1] * r), b[2] * r, mp);
    }

    // shadow blobs at bottom
    final shadows = [
      [-0.4, 0.5, 0.38], [0.4, 0.5, 0.36], [0.0, 0.6, 0.40],
    ];
    for (final b in shadows) {
      canvas.drawCircle(
          Offset(cx + b[0] * r, cy + b[1] * r), b[2] * r, dp);
    }

    // highlight blobs top-left
    final highlights = [
      [-0.35, -0.65, 0.32], [0.0, -0.7, 0.28], [-0.6, -0.3, 0.30],
    ];
    for (final b in highlights) {
      canvas.drawCircle(
          Offset(cx + b[0] * r, cy + b[1] * r), b[2] * r, lp);
    }

    // bloom: white/pink flower dots scattered
    if (bloom) {
      final fp = Paint()
        ..color = const Color(0xFFFFE8F0).withValues(alpha: 0.85);
      for (int i = 0; i < 12; i++) {
        final a = i * pi * 2 / 12 + t * pi * 0.5;
        final dist = r * (0.3 + (i % 3) * 0.22);
        canvas.drawCircle(
          Offset(cx + cos(a) * dist, cy + sin(a) * dist * 0.7),
          3.5,
          fp,
        );
      }
    }
  }

  // ══════════════════════════════════════════════════════
  //  JACARANDA  (жакаранда — зонтик, фиолетовые цветы)
  // ══════════════════════════════════════════════════════

  void _drawJacaranda(Canvas canvas, double cx, double base) {
    final trunkColor = health <= 10
        ? const Color(0xFF5C5060)
        : const Color(0xFF6A5870);
    _drawJacarandaTrunk(canvas, cx, base, trunkColor);

    if (health <= 10) {
      _drawJacarandaBareTop(canvas, cx, base - 120);
      return;
    }

    // canopy spread increases with health
    final spread = health <= 30 ? 55.0 : health <= 60 ? 75.0 : health <= 85 ? 92.0 : 102.0;
    final canopyH = health <= 30 ? 55.0 : health <= 60 ? 72.0 : health <= 85 ? 88.0 : 96.0;
    final canopyTop = base - 118 - canopyH;

    Color blobColor, blobDark;
    if (health <= 30) {
      blobColor = const Color(0xFF7A9040); blobDark = const Color(0xFF506020);
    } else if (health <= 60) {
      blobColor = const Color(0xFF5A8C38); blobDark = const Color(0xFF386020);
    } else if (health <= 85) {
      blobColor = const Color(0xFF8060C0); blobDark = const Color(0xFF5840A0);
    } else {
      blobColor = const Color(0xFF9060D0); blobDark = const Color(0xFF6040B0);
    }
    // only tint green stages, keep purple intact
    if (health <= 60) blobColor = _tintForSeason(blobColor);

    _drawJacarandaCanopy(
      canvas, cx, canopyTop, spread, canopyH,
      blobColor, blobDark,
      bloom: health >= 86, t: t,
    );
  }

  void _drawJacarandaTrunk(Canvas canvas, double cx, double base, Color color) {
    final p = Paint()..color = color;
    // slim trunk
    final path = Path()
      ..moveTo(cx - 8, base)
      ..quadraticBezierTo(cx - 6, base - 60, cx - 4, base - 120)
      ..lineTo(cx + 4, base - 120)
      ..quadraticBezierTo(cx + 6, base - 60, cx + 8, base)
      ..close();
    canvas.drawPath(path, p);
  }

  void _drawJacarandaBareTop(Canvas canvas, double cx, double topY) {
    final bp = Paint()
      ..color = const Color(0xFF5A4A68)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // wide spreading bare branches (umbrella shape)
    final tips = [
      Offset(cx - 80, topY - 20), Offset(cx - 55, topY - 55),
      Offset(cx - 20, topY - 70), Offset(cx + 20, topY - 70),
      Offset(cx + 55, topY - 55), Offset(cx + 80, topY - 20),
    ];
    for (final tip in tips) {
      canvas.drawLine(Offset(cx, topY), tip, bp);
      // twig
      canvas.drawLine(tip,
          Offset(tip.dx + (tip.dx - cx) * 0.15, tip.dy - 15),
          bp..strokeWidth = 1.5);
    }
  }

  void _drawJacarandaCanopy(
    Canvas canvas,
    double cx, double topY,
    double spread, double height,
    Color color, Color dark,
    {bool bloom = false, double t = 0}
  ) {
    final mp = Paint()..color = color;
    final dp = Paint()..color = dark;

    // main wide ellipse canopy
    final oval = Rect.fromCenter(
      center: Offset(cx, topY + height * 0.5),
      width: spread * 2,
      height: height,
    );
    canvas.drawOval(oval, mp);

    // blob clusters for fluffy edges
    final blobs = [
      [-1.0, 0.1, 0.35], [-0.75, -0.45, 0.38], [-0.4, -0.7, 0.34],
      [0.0, -0.8, 0.36], [0.4, -0.7, 0.34], [0.75, -0.45, 0.38],
      [1.0, 0.1, 0.35], [0.6, 0.4, 0.32], [-0.6, 0.4, 0.32],
    ];
    final cy = topY + height * 0.5;
    for (final b in blobs) {
      canvas.drawCircle(
        Offset(cx + b[0] * spread, cy + b[1] * height * 0.5),
        b[2] * height * 0.5,
        mp,
      );
    }

    // shadow at bottom
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, topY + height * 0.72),
        width: spread * 1.4,
        height: height * 0.38,
      ),
      dp,
    );

    // bloom: extra purple flower clusters + petals
    if (bloom) {
      final flowerP = Paint()
        ..color = const Color(0xFFBB88FF).withValues(alpha: 0.9);
      final centerP = Paint()
        ..color = const Color(0xFFFFFFCC).withValues(alpha: 0.8);

      for (int i = 0; i < 10; i++) {
        final a = i * pi * 2 / 10 + t * pi * 0.3;
        final dist = spread * (0.4 + (i % 3) * 0.18);
        final blobCx = cx + cos(a) * dist;
        final blobCy = cy + sin(a) * height * 0.35;
        canvas.drawCircle(Offset(blobCx, blobCy), 9, flowerP);
        canvas.drawCircle(Offset(blobCx, blobCy), 3, centerP);
      }
    }
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  void _drawTrunkRect(Canvas canvas, double cx, double base,
      {required double height, required double w, required Color color}) {
    final path = Path()
      ..moveTo(cx - w, base)
      ..lineTo(cx + w, base)
      ..lineTo(cx + w * 0.6, base - height)
      ..lineTo(cx - w * 0.6, base - height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawParticles(Canvas canvas) {
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: p.size * 2, height: p.size),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_TreePainter old) =>
      old.t != t || old.health != health ||
      old.treeType != treeType || old.season != season;
}

class _PineLayer {
  final double halfW, height, yFromBase;
  const _PineLayer(this.halfW, this.height, this.yFromBase);
}
