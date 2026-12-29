import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus/features/timer/domain/hourglass_theme.dart';

/// A single sand grain drawn as a tiny oval for granular texture.
class HourglassSandGrain {
  const HourglassSandGrain({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.phase,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final Color color;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HourglassSandGrain &&
        other.x == x &&
        other.y == y &&
        other.radius == radius &&
        other.phase == phase &&
        other.color == color;
  }

  @override
  int get hashCode => Object.hash(x, y, radius, phase, color);
}

/// A simulated falling/bouncing sand grain for the stream.
class FallingGrain {
  FallingGrain();

  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  double radius = 1.0;
  int colorIndex = 0;
  double opacity = 1.0;
  bool active = false;
  bool settled = false;
  double settleAge = 0;
  double phase = 0;
}

/// Hourglass geometry in pixel coordinates for a given render size.
class HourglassGeometry {
  HourglassGeometry._(
    this.width,
    this.height,
    this.cx,
    this.top,
    this.bottom,
    this.midY,
    this.bulbW,
    this.neckW,
    this.capH,
    this.topY,
    this.botY,
  );

  factory HourglassGeometry.of(double size) {
    final width = size;
    final height = size * 1.28;
    final cx = width / 2;
    final top = height * 0.10;
    final bottom = height * 0.90;
    final midY = (top + bottom) / 2;
    final bulbW = width * 0.34;
    final neckW = width * 0.055;
    final capH = height * 0.045;
    final topY = top + capH * 0.45;
    final botY = bottom - capH * 0.45;
    return HourglassGeometry._(
      width,
      height,
      cx,
      top,
      bottom,
      midY,
      bulbW,
      neckW,
      capH,
      topY,
      botY,
    );
  }

  final double width;
  final double height;
  final double cx;
  final double top;
  final double bottom;
  final double midY;
  final double bulbW;
  final double neckW;
  final double capH;
  final double topY;
  final double botY;

  /// Half-width of the glass interior at [y] (clamped to the bulb).
  double halfWidthAt(double y) {
    final topLimit = topY;
    final botLimit = botY;
    if (y <= midY) {
      final t = ((y - topLimit) / (midY - topLimit)).clamp(0.0, 1.0);
      final w = neckW + (bulbW - neckW) * (1 - math.pow(t, 1.75)).toDouble();
      return w;
    } else {
      final t = ((botLimit - y) / (botLimit - midY)).clamp(0.0, 1.0);
      final w = neckW + (bulbW - neckW) * (1 - math.pow(t, 1.75)).toDouble();
      return w;
    }
  }
}

/// Generates visible sand grains for texture and falling motion.
///
/// The solid sand mass is drawn separately; these grains add granular
/// detail and the visible falling stream.
List<HourglassSandGrain> generateHourglassGrains({
  required HourglassThemeData theme,
  required double progress,
  required bool isRunning,
  required double flowT,
  required double size,
}) {
  final g = HourglassGeometry.of(size);
  final rng = math.Random(20240928);
  final rawP = progress.clamp(0.0, 1.0);
  // Visual fill: keep some headspace at full (more realistic).
  final p = rawP * 0.82;
  final grains = <HourglassSandGrain>[];

  // Keep counts stable for tests/consistency.
  final total = (size * 4.2).round().clamp(600, 1600);
  final upperCount = (total * rawP).round();
  final lowerCount = total - upperCount;

  Color grainColor(math.Random r, {double highlight = 0.18}) {
    final t = r.nextDouble();
    if (t < 0.30) return theme.sand;
    if (t < 0.52) return theme.sandDark;
    if (t < 0.72) return theme.sandHighlight;
    if (t < 0.86) return theme.sandShadow;
    if (t < 0.94) return Color.lerp(theme.sand, theme.sandHighlight, 0.5)!;
    // bright glint / dark fleck
    return t < 0.97
        ? Color.lerp(theme.sandHighlight, const Color(0xFFFFF6D5), 0.7)!
        : const Color(0xFF5A3A1E);
  }

  double upperSurfaceY(double x) {
    final base = g.midY - 4 - (g.midY - g.topY - 10) * p;
    // Funnel dip centered above the neck; stronger as sand drains.
    final drain = (1 - p).clamp(0.0, 1.0);
    final funnelDepth = g.height * 0.055 * drain * (0.25 + 0.75 * p);
    final dx = (x - g.cx).abs();
    final width = g.bulbW * 0.75;
    final t = (dx / width).clamp(0.0, 1.0);
    final funnel = funnelDepth * math.pow(1 - t, 2.2).toDouble();
    return (base + funnel).clamp(g.topY, g.midY - 1);
  }

  final pile = _pileMetrics(g, p);

  // Upper chamber grain texture (placed inside the actual sand body).
  for (var i = 0; i < upperCount; i++) {
    final y = g.topY + rng.nextDouble() * (g.midY - g.topY - 2);
    final hw = g.halfWidthAt(y) * 0.96;
    final x = g.cx + (rng.nextDouble() * 2 - 1) * hw;
    final surface = upperSurfaceY(x);
    final yy =
        surface + rng.nextDouble() * math.max(0.5, (g.midY - 2) - surface);
    final hw2 = g.halfWidthAt(yy) * 0.96;
    final xx = x.clamp(g.cx - hw2, g.cx + hw2);
    grains.add(
      HourglassSandGrain(
        x: xx,
        y: yy,
        radius: 0.55 + rng.nextDouble() * 1.25,
        color: grainColor(rng),
        phase: rng.nextDouble() * math.pi * 2,
      ),
    );
  }

  // Bottom chamber grain texture.
  for (var i = 0; i < lowerCount; i++) {
    final yBase = g.midY + 2 + rng.nextDouble() * (g.botY - g.midY - 4);
    final hw = g.halfWidthAt(yBase) * 0.96;
    final x = g.cx + (rng.nextDouble() * 2 - 1) * hw;
    final surface = _pileSurfaceY(x, g, pile);
    final yy = math.max(surface, yBase).clamp(g.midY + 1.0, g.botY - 1.0);
    final hw2 = g.halfWidthAt(yy) * 0.96;
    final xx = x.clamp(g.cx - hw2, g.cx + hw2);
    grains.add(
      HourglassSandGrain(
        x: xx,
        y: yy,
        radius: 0.55 + rng.nextDouble() * 1.25,
        color: grainColor(rng),
        phase: rng.nextDouble() * math.pi * 2,
      ),
    );
  }

  return grains;
}

class _PileMetrics {
  const _PileMetrics({
    required this.peakY,
    required this.slope,
    required this.fillLevelY,
  });
  final double peakY;
  final double slope;
  final double fillLevelY;
}

_PileMetrics _pileMetrics(HourglassGeometry g, double visualProgress) {
  final p = visualProgress.clamp(0.0, 1.0);
  final slope = math.tan(33 * math.pi / 180); // ~33 degrees
  final maxDepth = (g.botY - g.midY - 10) * (1 - p);
  final peakY = g.botY - maxDepth;
  double fillLevelY = g.botY + 1;
  for (double y = peakY; y <= g.botY; y += 1.5) {
    final hw = g.halfWidthAt(y) * 0.96;
    final coneHalf = (y - peakY) / slope;
    if (coneHalf >= hw) {
      fillLevelY = y;
      break;
    }
  }
  return _PileMetrics(peakY: peakY, slope: slope, fillLevelY: fillLevelY);
}

double _pileSurfaceY(double x, HourglassGeometry g, _PileMetrics pile) {
  final dx = (x - g.cx).abs();
  final coneY = pile.peakY + dx * pile.slope;
  if (pile.fillLevelY <= g.botY) {
    final overflowSurface = pile.fillLevelY - (g.botY - pile.fillLevelY) * 0.08;
    final capped = math.min(coneY, overflowSurface);
    return math.max(pile.peakY, capped);
  }
  return math.max(pile.peakY, coneY);
}

/// Paints the hourglass with physically-plausible sand shapes.
class HourglassParticlePainter extends CustomPainter {
  HourglassParticlePainter({
    required this.theme,
    required this.grains,
    required this.progress,
    required this.isRunning,
    required this.flowT,
    this.fallingGrains = const <FallingGrain>[],
    super.repaint,
  });

  final HourglassThemeData theme;
  final List<HourglassSandGrain> grains;
  final double progress;
  final bool isRunning;
  final double flowT;
  final List<FallingGrain> fallingGrains;

  @override
  void paint(Canvas canvas, Size size) {
    final g = HourglassGeometry.of(size.width);
    final rawP = progress.clamp(0.0, 1.0);
    final p = rawP * 0.82;
    _drawAmbient(canvas, size, g);
    _drawFrame(canvas, g);
    _drawGlass(canvas, g);

    canvas.save();
    canvas.clipPath(_glassPath(g));
    _drawUpperSand(canvas, g, p);
    _drawLowerSand(canvas, g, p);
    _drawStream(canvas, g, p);
    _drawGrains(canvas);
    _drawFallingGrains(canvas);
    canvas.restore();

    _drawGlassHighlights(canvas, g);
  }

  void _drawAmbient(Canvas canvas, Size size, HourglassGeometry g) {
    final paint = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              theme.accent.withValues(alpha: 0.18),
              theme.accent.withValues(alpha: 0.06),
              Colors.transparent,
            ],
            stops: const <double>[0.0, 0.45, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: Offset(g.cx, g.midY),
              radius: size.width * 0.6,
            ),
          );
    canvas.drawCircle(Offset(g.cx, g.midY), size.width * 0.6, paint);
  }

  void _drawFrame(Canvas canvas, HourglassGeometry g) {
    if (!theme.hasSupports) return;
    final topRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(g.cx, g.top - g.capH * 0.1),
        width: g.bulbW * 2.2,
        height: g.capH,
      ),
      const Radius.circular(6),
    );
    final bottomRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(g.cx, g.bottom + g.capH * 0.1),
        width: g.bulbW * 2.2,
        height: g.capH,
      ),
      const Radius.circular(6),
    );
    final framePaint = Paint()
      ..shader =
          LinearGradient(
            colors: <Color>[theme.frameTop, theme.frameMid, theme.frameBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(
            Rect.fromLTWH(
              g.cx - g.bulbW,
              g.top - g.capH,
              g.bulbW * 2,
              g.bottom - g.top + g.capH * 2,
            ),
          );
    canvas.drawRRect(topRect, framePaint);
    canvas.drawRRect(bottomRect, framePaint);

    final pillarPaint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          theme.frameTop.withValues(alpha: 0.95),
          theme.frameDark,
          theme.frameTop.withValues(alpha: 0.85),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, g.top, g.bulbW * 2.4, g.bottom - g.top));
    final pillarW = g.bulbW * 0.16;
    for (final dx in [-g.bulbW * 1.05, g.bulbW * 1.05 - pillarW]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          g.cx + dx,
          g.top + g.capH * 0.35,
          pillarW,
          g.bottom - g.top - g.capH * 0.7,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(r, pillarPaint);
    }
  }

  Path _glassPath(HourglassGeometry g) {
    final topY = g.top + g.capH * 0.45;
    final botY = g.bottom - g.capH * 0.45;
    final path = Path();
    path.moveTo(g.cx - g.bulbW, topY);
    path.quadraticBezierTo(
      g.cx - g.bulbW,
      g.midY - (g.midY - topY) * 0.25,
      g.cx - g.neckW,
      g.midY,
    );
    path.quadraticBezierTo(
      g.cx - g.bulbW,
      g.midY + (botY - g.midY) * 0.25,
      g.cx - g.bulbW,
      botY,
    );
    path.lineTo(g.cx + g.bulbW, botY);
    path.quadraticBezierTo(
      g.cx + g.bulbW,
      g.midY + (botY - g.midY) * 0.25,
      g.cx + g.neckW,
      g.midY,
    );
    path.quadraticBezierTo(
      g.cx + g.bulbW,
      g.midY - (g.midY - topY) * 0.25,
      g.cx + g.bulbW,
      topY,
    );
    path.close();
    return path;
  }

  void _drawGlass(Canvas canvas, HourglassGeometry g) {
    final path = _glassPath(g);
    final rect = Rect.fromLTWH(
      g.cx - g.bulbW,
      g.top,
      g.bulbW * 2,
      g.bottom - g.top,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.glassTint.withValues(alpha: theme.glassAlpha),
            theme.glassTint.withValues(alpha: theme.glassAlpha * 0.6),
            theme.glassTint.withValues(alpha: theme.glassAlpha * 0.8),
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = theme.edgeColor.withValues(alpha: 0.28),
    );
  }

  double _upperSurfaceY(double x, HourglassGeometry g, double p) {
    final base = g.midY - 4 - (g.midY - g.topY - 10) * p;
    final drain = (1 - p).clamp(0.0, 1.0);
    final funnelDepth = g.height * 0.055 * drain * (0.25 + 0.75 * p);
    final dx = (x - g.cx).abs();
    final width = g.bulbW * 0.75;
    final t = (dx / width).clamp(0.0, 1.0);
    final funnel = funnelDepth * math.pow(1 - t, 2.2).toDouble();
    return (base + funnel).clamp(g.topY, g.midY - 1);
  }

  Path _upperChamberPath(HourglassGeometry g) {
    final topY = g.top + g.capH * 0.45;
    final p = Path();
    p.moveTo(g.cx - g.bulbW, topY);
    p.quadraticBezierTo(
      g.cx - g.bulbW,
      g.midY - (g.midY - topY) * 0.25,
      g.cx - g.neckW,
      g.midY,
    );
    p.lineTo(g.cx + g.neckW, g.midY);
    p.quadraticBezierTo(
      g.cx + g.bulbW,
      g.midY - (g.midY - topY) * 0.25,
      g.cx + g.bulbW,
      topY,
    );
    p.close();
    return p;
  }

  Path _lowerChamberPath(HourglassGeometry g) {
    final botY = g.bottom - g.capH * 0.45;
    final p = Path();
    p.moveTo(g.cx - g.neckW, g.midY);
    p.quadraticBezierTo(
      g.cx - g.bulbW,
      g.midY + (botY - g.midY) * 0.25,
      g.cx - g.bulbW,
      botY,
    );
    p.lineTo(g.cx + g.bulbW, botY);
    p.quadraticBezierTo(
      g.cx + g.bulbW,
      g.midY + (botY - g.midY) * 0.25,
      g.cx + g.neckW,
      g.midY,
    );
    p.close();
    return p;
  }

  Path _upperSandPath(HourglassGeometry g, double p) {
    // Area BELOW the sand surface, down to the neck. Intersected with glass.
    final surface = Path();
    final left = g.cx - g.bulbW - 2;
    final right = g.cx + g.bulbW + 2;
    surface.moveTo(left, _upperSurfaceY(left, g, p));
    for (double x = left; x <= right; x += 2) {
      surface.lineTo(x, _upperSurfaceY(x, g, p));
    }
    surface.lineTo(right, g.midY + 2);
    surface.lineTo(left, g.midY + 2);
    surface.close();
    return Path.combine(PathOperation.intersect, _upperChamberPath(g), surface);
  }

  Path _lowerSandPath(HourglassGeometry g, double p) {
    final pile = _pileMetrics(g, p);
    if (pile.peakY >= g.botY - 1) return Path();
    // Area BELOW the mountain outline, down to the floor. Intersected with glass.
    final region = Path();
    final left = g.cx - g.bulbW - 2;
    final right = g.cx + g.bulbW + 2;
    region.moveTo(left, _pileSurfaceY(left, g, pile));
    for (double x = left; x <= right; x += 2) {
      region.lineTo(x, _pileSurfaceY(x, g, pile));
    }
    region.lineTo(right, g.botY + 2);
    region.lineTo(left, g.botY + 2);
    region.close();
    return Path.combine(PathOperation.intersect, _lowerChamberPath(g), region);
  }

  void _drawUpperSand(Canvas canvas, HourglassGeometry g, double p) {
    if (p <= 0.005) return;
    final path = _upperSandPath(g, p);
    canvas.drawPath(
      path,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                theme.sandHighlight,
                theme.sand,
                theme.sandDark,
                theme.sandShadow,
              ],
              stops: const <double>[0.0, 0.35, 0.72, 1.0],
            ).createShader(
              Rect.fromLTRB(g.cx - g.bulbW, g.topY, g.cx + g.bulbW, g.midY),
            ),
    );
    // Surface highlight.
    final surface = Path();
    bool started = false;
    for (double x = g.cx - g.bulbW * 0.8; x <= g.cx + g.bulbW * 0.8; x += 2) {
      final y = _upperSurfaceY(x, g, p);
      final hw = g.halfWidthAt(y) * 0.92;
      if (x < g.cx - hw || x > g.cx + hw) continue;
      if (!started) {
        surface.moveTo(x, y);
        started = true;
      } else {
        surface.lineTo(x, y);
      }
    }
    canvas.drawPath(
      surface,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.16),
    );
  }

  void _drawLowerSand(Canvas canvas, HourglassGeometry g, double p) {
    final pile = _pileMetrics(g, p);
    if (pile.peakY >= g.botY - 1) return;
    final path = _lowerSandPath(g, p);
    if (path.computeMetrics().isEmpty) return;

    canvas.drawPath(
      path,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                theme.sandHighlight,
                theme.sand,
                theme.sandDark,
                theme.sandShadow,
              ],
              stops: const <double>[0.0, 0.30, 0.70, 1.0],
            ).createShader(
              Rect.fromLTRB(g.cx - g.bulbW, pile.peakY, g.cx + g.bulbW, g.botY),
            ),
    );

    // Peak highlight.
    final peakY = pile.peakY;
    canvas.drawPath(
      Path()
        ..moveTo(g.cx - g.bulbW * 0.22, peakY + (g.botY - peakY) * 0.22)
        ..quadraticBezierTo(
          g.cx,
          peakY - 1.0,
          g.cx + g.bulbW * 0.14,
          peakY + (g.botY - peakY) * 0.28,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.white.withValues(alpha: 0.15),
    );
  }

  void _drawStream(Canvas canvas, HourglassGeometry g, double p) {
    if (p <= 0.01 || p >= 0.995) return;
    final pile = _pileMetrics(g, p);
    final startY = _upperSurfaceY(g.cx, g, p) + 1.5;
    final endY = (pile.peakY - 1.0).clamp(startY + 4, g.botY - 2);
    if (endY <= startY) return;

    // Faint tapered core only (no solid constant-width stream).
    final core = Path();
    const steps = 20;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = startY + (endY - startY) * t;
      final w = (2.0 - 1.2 * t); // ~4px at neck down to ~1.6px
      if (i == 0) {
        core.moveTo(g.cx - w, y);
      } else {
        core.lineTo(g.cx - w, y);
      }
    }
    for (var i = steps; i >= 0; i--) {
      final t = i / steps;
      final y = startY + (endY - startY) * t;
      final w = (2.0 - 1.2 * t);
      core.lineTo(g.cx + w, y);
    }
    core.close();
    canvas.drawPath(
      core,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            theme.sandHighlight.withValues(alpha: 0.38),
            theme.sand.withValues(alpha: 0.22),
            theme.sand.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.75, 1.0],
        ).createShader(Rect.fromLTRB(g.cx - 3, startY, g.cx + 3, endY)),
    );
  }

  void _drawFallingGrains(Canvas canvas) {
    if (fallingGrains.isEmpty) return;
    final paint = Paint()..style = PaintingStyle.fill;
    final colors = <Color>[
      const Color(0xFFF2D79B),
      theme.sand,
      const Color(0xFFB9823C),
    ];
    for (final grain in fallingGrains) {
      if (!grain.active || grain.opacity <= 0.02) continue;
      paint.color = colors[grain.colorIndex % colors.length].withValues(
        alpha: grain.opacity.clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(grain.x, grain.y), grain.radius, paint);
    }
  }

  void _drawGrains(Canvas canvas) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final grain in grains) {
      paint.color = grain.color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(grain.x, grain.y),
          width: grain.radius * 2.0,
          height: grain.radius * (1.3 + 0.35 * math.sin(grain.phase)),
        ),
        paint,
      );
    }
  }

  void _drawGlassHighlights(Canvas canvas, HourglassGeometry g) {
    final topY = g.top + g.capH * 0.45;
    final botY = g.bottom - g.capH * 0.45;
    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.22);
    final leftPath = Path()
      ..moveTo(g.cx - g.bulbW * 0.72, topY + 18)
      ..quadraticBezierTo(
        g.cx - g.bulbW * 0.78,
        g.midY - 30,
        g.cx - g.neckW * 1.8,
        g.midY - 10,
      );
    canvas.drawPath(leftPath, highlight);
    final rightPath = Path()
      ..moveTo(g.cx + g.bulbW * 0.68, botY - 20)
      ..quadraticBezierTo(
        g.cx + g.bulbW * 0.75,
        g.midY + 35,
        g.cx + g.neckW * 1.8,
        g.midY + 10,
      );
    canvas.drawPath(
      rightPath,
      highlight..color = Colors.white.withValues(alpha: 0.10),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(g.cx - g.bulbW * 0.35, topY + 22),
        width: g.bulbW * 0.22,
        height: 10,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );
  }

  @override
  bool shouldRepaint(covariant HourglassParticlePainter old) {
    return old.theme != theme ||
        old.grains != grains ||
        old.progress != progress ||
        old.isRunning != isRunning ||
        old.flowT != flowT;
  }
}
