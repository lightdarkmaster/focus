import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/hourglass_geometry.dart';
import 'package:focus/features/timer/domain/hourglass_theme.dart';

/// Texture category for a static sand grain.
enum HourglassGrainKind { sand, highlight, dark, shadow, fleck, glint }

/// A single static sand grain drawn inside the glass.
class HourglassSandGrain {
  const HourglassSandGrain({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.phase,
    this.kind = HourglassGrainKind.sand,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final Color color;
  final HourglassGrainKind kind;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HourglassSandGrain &&
        other.x == x &&
        other.y == y &&
        other.radius == radius &&
        other.phase == phase &&
        other.color == color &&
        other.kind == kind;
  }

  @override
  int get hashCode => Object.hash(x, y, radius, phase, color, kind);
}

/// A simulated falling/bouncing grain for the animated stream.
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

HourglassGrainKind _pickGrainKind(
  math.Random rng,
  HourglassSandTexture texture,
) {
  final roll = rng.nextDouble();
  switch (texture) {
    case HourglassSandTexture.fineGolden:
      if (roll < 0.16) return HourglassGrainKind.highlight;
      if (roll < 0.72) return HourglassGrainKind.sand;
      if (roll < 0.90) return HourglassGrainKind.dark;
      if (roll < 0.96) return HourglassGrainKind.shadow;
      return HourglassGrainKind.glint;
    case HourglassSandTexture.beachShell:
      if (roll < 0.11) return HourglassGrainKind.fleck;
      if (roll < 0.27) return HourglassGrainKind.highlight;
      if (roll < 0.84) return HourglassGrainKind.sand;
      if (roll < 0.97) return HourglassGrainKind.dark;
      return HourglassGrainKind.glint;
    case HourglassSandTexture.coarseGrain:
      if (roll < 0.12) return HourglassGrainKind.fleck;
      if (roll < 0.28) return HourglassGrainKind.highlight;
      if (roll < 0.72) return HourglassGrainKind.sand;
      if (roll < 0.94) return HourglassGrainKind.dark;
      return HourglassGrainKind.shadow;
    case HourglassSandTexture.fineShimmer:
      if (roll < 0.12) return HourglassGrainKind.glint;
      if (roll < 0.34) return HourglassGrainKind.highlight;
      if (roll < 0.84) return HourglassGrainKind.sand;
      if (roll < 0.95) return HourglassGrainKind.dark;
      return HourglassGrainKind.fleck;
    case HourglassSandTexture.volcanicGlint:
      if (roll < 0.10) return HourglassGrainKind.glint;
      if (roll < 0.26) return HourglassGrainKind.highlight;
      if (roll < 0.66) return HourglassGrainKind.sand;
      if (roll < 0.88) return HourglassGrainKind.dark;
      if (roll < 0.96) return HourglassGrainKind.fleck;
      return HourglassGrainKind.shadow;
    case HourglassSandTexture.royalPurple:
      if (roll < 0.09) return HourglassGrainKind.glint;
      if (roll < 0.28) return HourglassGrainKind.highlight;
      if (roll < 0.78) return HourglassGrainKind.sand;
      if (roll < 0.94) return HourglassGrainKind.dark;
      return HourglassGrainKind.fleck;
  }
}

Color _grainColor(
  HourglassTheme theme,
  HourglassGrainKind kind,
  math.Random rng,
) {
  switch (kind) {
    case HourglassGrainKind.sand:
      return theme.sand;
    case HourglassGrainKind.highlight:
      return Color.lerp(
        theme.sandHighlight,
        theme.sand,
        rng.nextDouble() * 0.3,
      )!;
    case HourglassGrainKind.dark:
      return Color.lerp(
        theme.sandDark,
        theme.sandShadow,
        rng.nextDouble() * 0.3,
      )!;
    case HourglassGrainKind.shadow:
      return theme.sandShadow;
    case HourglassGrainKind.fleck:
      return theme.sandFleck;
    case HourglassGrainKind.glint:
      return theme.sandGlint;
  }
}

double _grainRadiusFor(
  HourglassTheme theme,
  HourglassGrainKind kind,
  math.Random rng,
  double size,
) {
  final scale = (size / 280.0).clamp(0.42, 1.6);
  final base = theme.grainSize * scale;
  final variation = 0.58 + rng.nextDouble() * 0.82;
  switch (kind) {
    case HourglassGrainKind.glint:
      return base * (0.35 + rng.nextDouble() * 0.25);
    case HourglassGrainKind.fleck:
      return base * (0.7 + rng.nextDouble() * 0.5);
    case HourglassGrainKind.highlight:
      return base * variation * 0.88;
    default:
      return base * variation;
  }
}

/// Generates deterministic sand grains for the given progress and theme.
List<HourglassSandGrain> generateHourglassGrains({
  required HourglassTheme theme,
  required double progress,
  required bool isRunning,
  required double flowT,
  required double size,
}) {
  final g = theme.geometryFor(size);
  final rng = math.Random(20240928);
  final rawP = progress.clamp(0.0, 1.0);
  final total = (size * 4.2 * theme.grainDensity).round().clamp(180, 2000);
  final upperCount = (total * rawP).round();
  final lowerCount = total - upperCount;
  final grains = <HourglassSandGrain>[];

  final inset = math.max(1.0, size * 0.008);
  for (var i = 0; i < upperCount; i++) {
    final kind = _pickGrainKind(rng, theme.sandTexture);
    final radius = _grainRadiusFor(theme, kind, rng, size);
    final ySample =
        g.topY +
        inset +
        rng.nextDouble() * math.max(0.5, g.upperHeight - inset * 2);
    final hw = g.halfWidthAt(ySample) * 0.94;
    final x = g.cx + (rng.nextDouble() * 2 - 1) * hw;
    final surface = g.upperSurfaceY(x, rawP);
    final yMin = surface + radius * 0.2;
    final yMax = g.neckTopY - radius * 0.25;
    final yy = (yMin + rng.nextDouble() * math.max(0.01, yMax - yMin)).clamp(
      g.topY + radius * 0.25,
      g.neckTopY - radius * 0.1,
    );
    final xx = g.clampX(x, yy, margin: radius * 0.15);
    grains.add(
      HourglassSandGrain(
        x: xx,
        y: yy,
        radius: radius,
        color: _grainColor(theme, kind, rng),
        phase: rng.nextDouble() * math.pi * 2,
        kind: kind,
      ),
    );
  }

  final pile = g.pileMetrics(rawP);
  for (var i = 0; i < lowerCount; i++) {
    final kind = _pickGrainKind(rng, theme.sandTexture);
    final radius = _grainRadiusFor(theme, kind, rng, size);
    final ySample =
        g.neckBottomY +
        inset +
        rng.nextDouble() * math.max(0.5, g.lowerHeight - inset * 2);
    final hw = g.halfWidthAt(ySample) * 0.94;
    final x = g.cx + (rng.nextDouble() * 2 - 1) * hw;
    final surface = g.pileSurfaceY(x, pile) + radius * 0.2;
    final yMin = math.max(surface, ySample);
    final yMax = g.botY - radius * 0.25;
    final yy = (yMin + rng.nextDouble() * math.max(0.01, yMax - yMin)).clamp(
      g.neckBottomY + radius * 0.2,
      g.botY - radius * 0.2,
    );
    final xx = g.clampX(x, yy, margin: radius * 0.15);
    grains.add(
      HourglassSandGrain(
        x: xx,
        y: yy,
        radius: radius,
        color: _grainColor(theme, kind, rng),
        phase: rng.nextDouble() * math.pi * 2,
        kind: kind,
      ),
    );
  }
  return grains;
}

class _FrameLayout {
  const _FrameLayout({
    required this.topCenterY,
    required this.bottomCenterY,
    required this.topWidth,
    required this.bottomWidth,
    required this.capHeight,
    required this.postCenterX,
    required this.postWidth,
    required this.roundCapRadius,
    required this.shadowCenterY,
    required this.shadowHalfWidth,
  });

  final double topCenterY;
  final double bottomCenterY;
  final double topWidth;
  final double bottomWidth;
  final double capHeight;
  final double postCenterX;
  final double postWidth;
  final double roundCapRadius;
  final double shadowCenterY;
  final double shadowHalfWidth;

  factory _FrameLayout.of(HourglassTheme theme, HourglassGeometry g) {
    final w = g.width;
    final h = g.height;
    switch (theme.frameStyle) {
      case HourglassFrameDesign.turnedWalnut:
        return _FrameLayout(
          topCenterY: h * 0.088,
          bottomCenterY: h * 0.855,
          topWidth: w * 0.82,
          bottomWidth: w * 0.86,
          capHeight: h * 0.085,
          postCenterX: w * 0.365,
          postWidth: w * 0.058,
          roundCapRadius: 0,
          shadowCenterY: h * 0.93,
          shadowHalfWidth: w * 0.36,
        );
      case HourglassFrameDesign.slimRods:
        return _FrameLayout(
          topCenterY: h * 0.068,
          bottomCenterY: h * 0.932,
          topWidth: w * 0.72,
          bottomWidth: w * 0.72,
          capHeight: h * 0.04,
          postCenterX: g.bulbW + w * 0.06,
          postWidth: w * 0.016,
          roundCapRadius: 0,
          shadowCenterY: h * 0.965,
          shadowHalfWidth: w * 0.32,
        );
      case HourglassFrameDesign.bambooRope:
        return _FrameLayout(
          topCenterY: h * 0.155,
          bottomCenterY: h * 0.845,
          topWidth: w * 0.965,
          bottomWidth: w * 0.965,
          capHeight: h * 0.055,
          postCenterX: g.bulbW + w * 0.075,
          postWidth: w * 0.095,
          roundCapRadius: 0,
          shadowCenterY: h * 0.905,
          shadowHalfWidth: w * 0.42,
        );
      case HourglassFrameDesign.roseGoldArms:
        return _FrameLayout(
          topCenterY: h * 0.13,
          bottomCenterY: h * 0.86,
          topWidth: w * 0.30,
          bottomWidth: w * 0.30,
          capHeight: w * 0.30,
          postCenterX: w * 0.40,
          postWidth: w * 0.018,
          roundCapRadius: w * 0.15,
          shadowCenterY: h * 0.972,
          shadowHalfWidth: w * 0.34,
        );
      case HourglassFrameDesign.angularObsidian:
        return _FrameLayout(
          topCenterY: h * 0.095,
          bottomCenterY: h * 0.905,
          topWidth: w * 0.76,
          bottomWidth: w * 0.76,
          capHeight: h * 0.075,
          postCenterX: w * 0.415,
          postWidth: w * 0.05,
          roundCapRadius: 0,
          shadowCenterY: h * 0.955,
          shadowHalfWidth: w * 0.33,
        );
      case HourglassFrameDesign.brassMarble:
        return _FrameLayout(
          topCenterY: h * 0.088,
          bottomCenterY: h * 0.91,
          topWidth: w * 0.90,
          bottomWidth: w * 0.96,
          capHeight: h * 0.05,
          postCenterX: g.bulbW + w * 0.055,
          postWidth: w * 0.052,
          roundCapRadius: 0,
          shadowCenterY: h * 0.972,
          shadowHalfWidth: w * 0.42,
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Shared painting helpers (no per-frame blur; gradients and strokes only).
// ---------------------------------------------------------------------------

Paint _linearPaint(
  Rect rect,
  List<Color> colors, {
  List<double>? stops,
  Alignment begin = Alignment.topLeft,
  Alignment end = Alignment.bottomRight,
}) {
  return Paint()
    ..shader = LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
      stops: stops,
    ).createShader(rect);
}

void _drawWoodSurface(
  Canvas canvas,
  Path clip,
  Rect bounds,
  HourglassTheme theme, {
  required bool vertical,
  int grainLines = 6,
  double sheen = 0.5,
}) {
  final m = theme.materials;
  canvas.save();
  canvas.clipPath(clip);
  canvas.drawRect(
    bounds,
    _linearPaint(
      bounds,
      <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
      stops: const <double>[0, 0.18, 0.55, 1],
      begin: vertical ? Alignment.centerLeft : Alignment.topLeft,
      end: vertical ? Alignment.centerRight : Alignment.bottomRight,
    ),
  );

  for (var i = 0; i < grainLines; i++) {
    final f = (i + 0.85) / (grainLines + 1);
    final light = i.isOdd;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, bounds.shortestSide * 0.018)
      ..color = (light ? m.frameHighlight : m.frameEdge).withValues(
        alpha: light ? 0.22 : 0.18,
      );
    final grain = Path();
    if (vertical) {
      final x0 = bounds.left + bounds.width * f;
      grain.moveTo(x0, bounds.top);
      for (var s = 1; s <= 9; s++) {
        final t = s / 9;
        final wobble =
            math.sin(t * math.pi * 2.1 + i * 1.7) * bounds.width * 0.055;
        grain.lineTo(x0 + wobble, bounds.top + bounds.height * t);
      }
    } else {
      final y0 = bounds.top + bounds.height * f;
      grain.moveTo(bounds.left, y0);
      for (var s = 1; s <= 9; s++) {
        final t = s / 9;
        final wobble =
            math.sin(t * math.pi * 2.1 + i * 1.3) * bounds.height * 0.07;
        grain.lineTo(bounds.left + bounds.width * t, y0 + wobble * 0.35);
      }
    }
    canvas.drawPath(grain, paint);
  }

  final sheenRect = vertical
      ? Rect.fromLTWH(
          bounds.left,
          bounds.top,
          bounds.width * 0.34,
          bounds.height,
        )
      : Rect.fromLTWH(
          bounds.left,
          bounds.top,
          bounds.width,
          bounds.height * 0.34,
        );
  canvas.drawRect(
    sheenRect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.center,
        colors: <Color>[
          m.frameHighlight.withValues(alpha: 0.26 * sheen),
          Colors.transparent,
        ],
      ).createShader(sheenRect),
  );
  canvas.restore();
}

void _drawBrushedMetal(
  Canvas canvas,
  Path clip,
  Rect bounds,
  HourglassTheme theme, {
  required bool vertical,
  int streaks = 8,
}) {
  final m = theme.materials;
  canvas.save();
  canvas.clipPath(clip);
  canvas.drawRect(
    bounds,
    _linearPaint(
      bounds,
      <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
      stops: const <double>[0, 0.16, 0.55, 1],
      begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
      end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
    ),
  );
  // Directional brushed streaks along the long axis.
  for (var i = 0; i < streaks; i++) {
    final f = (i + 0.5) / streaks;
    final light = i.isEven;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.45, bounds.shortestSide * 0.055)
      ..color = (light ? m.frameHighlight : m.frameEdge).withValues(
        alpha: light ? 0.30 : 0.16,
      );
    if (vertical) {
      final x = bounds.left + bounds.width * f;
      final start = bounds.top + bounds.height * (0.02 + (i % 3) * 0.03);
      final end = bounds.bottom - bounds.height * (0.02 + (i % 2) * 0.04);
      canvas.drawLine(Offset(x, start), Offset(x, end), paint);
    } else {
      final y = bounds.top + bounds.height * f;
      final start = bounds.left + bounds.width * (0.02 + (i % 3) * 0.03);
      final end = bounds.right - bounds.width * (0.02 + (i % 2) * 0.04);
      canvas.drawLine(Offset(start, y), Offset(end, y), paint);
    }
  }
  // Crisp highlight along the light-facing edge.
  final edgePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.0, bounds.shortestSide * 0.16)
    ..color = m.frameHighlight.withValues(alpha: 0.55);
  if (vertical) {
    canvas.drawLine(
      Offset(bounds.left + bounds.width * 0.18, bounds.top),
      Offset(bounds.left + bounds.width * 0.18, bounds.bottom),
      edgePaint,
    );
  } else {
    canvas.drawLine(
      Offset(bounds.left, bounds.top + bounds.height * 0.20),
      Offset(bounds.right, bounds.top + bounds.height * 0.20),
      edgePaint,
    );
  }
  canvas.restore();
}

void _drawMatteMetal(
  Canvas canvas,
  Path clip,
  Rect bounds,
  HourglassTheme theme,
) {
  final m = theme.materials;
  canvas.save();
  canvas.clipPath(clip);
  canvas.drawRect(
    bounds,
    _linearPaint(
      bounds,
      <Color>[m.frameLight, m.frameMid, m.frameDark],
      stops: const <double>[0, 0.38, 1],
    ),
  );
  // Sparse, low-contrast angular brush marks for matte black metal.
  for (var i = 0; i < 13; i++) {
    final f = (i + 0.7) / 14;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.5, bounds.shortestSide * 0.018)
      ..color = (i.isEven ? m.frameHighlight : m.frameShadow).withValues(
        alpha: i.isEven ? 0.09 : 0.16,
      );
    final p = Path()
      ..moveTo(bounds.left + bounds.width * f, bounds.top)
      ..lineTo(
        bounds.left + bounds.width * (f + 0.08) - bounds.width * 0.04,
        bounds.bottom,
      );
    canvas.drawPath(p, paint);
  }
  canvas.restore();
}

void _drawMarble(
  Canvas canvas,
  Path clip,
  Rect bounds,
  HourglassTheme theme, {
  required int seed,
}) {
  final m = theme.materials;
  canvas.save();
  canvas.clipPath(clip);
  canvas.drawRect(
    bounds,
    _linearPaint(
      bounds,
      <Color>[m.secondaryLight, m.secondaryMid, m.secondaryDark],
      stops: const <double>[0, 0.58, 1],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
  // Veins: thin irregular waves with a few branches.
  for (var i = 0; i < 5; i++) {
    final baseY = bounds.top + bounds.height * (0.16 + i * 0.17);
    final vein = Path();
    vein.moveTo(bounds.left - 2, baseY);
    for (var s = 1; s <= 9; s++) {
      final t = s / 9;
      final x = bounds.left + bounds.width * t;
      final wobble =
          math.sin(t * math.pi * (2.2 + seed * 0.13) + i * 1.9 + seed) *
              bounds.height *
              0.12 +
          math.sin(t * 11 + i) * bounds.height * 0.035;
      vein.lineTo(x, baseY + wobble);
    }
    canvas.drawPath(
      vein,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(0.6, bounds.height * (i == 1 ? 0.07 : 0.035))
        ..color =
            (i == 1
                    ? theme.materials.secondaryVein
                    : theme.materials.secondaryDark)
                .withValues(alpha: i == 1 ? 0.48 : 0.28),
    );
  }
  canvas.drawRect(
    Rect.fromLTWH(bounds.left, bounds.top, bounds.width, bounds.height * 0.30),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.38),
          Colors.transparent,
        ],
      ).createShader(bounds),
  );
  canvas.restore();
}

Path _chamferedRectPath(Rect r, double cut) {
  return Path()
    ..moveTo(r.left + cut, r.top)
    ..lineTo(r.right - cut, r.top)
    ..lineTo(r.right, r.top + cut)
    ..lineTo(r.right, r.bottom - cut)
    ..lineTo(r.right - cut, r.bottom)
    ..lineTo(r.left + cut, r.bottom)
    ..lineTo(r.left, r.bottom - cut)
    ..lineTo(r.left, r.top + cut)
    ..close();
}

void _outlinePath(
  Canvas canvas,
  Path path,
  Color color, {
  double width = 1.4,
  double alpha = 0.5,
}) {
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color.withValues(alpha: alpha),
  );
}

void _drawRopeBinding(
  Canvas canvas,
  Offset center,
  double width,
  double height,
  HourglassTheme theme,
  int loops,
) {
  final m = theme.materials;
  final loopH = height / loops;
  final rng = math.Random(width.round() * 31 + loops);
  for (var i = 0; i < loops; i++) {
    final cy = center.dy - height / 2 + loopH * (i + 0.5);
    final rect = Rect.fromCenter(
      center: Offset(center.dx, cy),
      width: width,
      height: loopH * 1.05,
    );
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(loopH * 0.55));
    final path = Path()..addRRect(rr);
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      rect,
      _linearPaint(
        rect,
        <Color>[m.secondaryLight, m.secondaryMid, m.secondaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    // Twisted strands.
    for (var s = 0; s < 5; s++) {
      final t = (s + 0.5) / 5;
      final x = rect.left + rect.width * t;
      final twist = Path()
        ..moveTo(x - loopH * 0.45, rect.top)
        ..lineTo(x + loopH * 0.45, rect.bottom);
      canvas.drawPath(
        twist,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, loopH * 0.16)
          ..color = (s.isEven ? m.secondaryDark : m.secondaryLight).withValues(
            alpha: 0.55,
          ),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, rect.width, loopH * 0.26),
      Paint()..color = m.secondaryLight.withValues(alpha: 0.25),
    );
    canvas.restore();
    _outlinePath(canvas, path, m.frameEdge, width: 1.0, alpha: 0.55);
    if (rng.nextInt(3) == 0) {
      // Tiny fibre highlight keeps rope from looking flat.
      canvas.drawLine(
        Offset(rect.left + width * 0.18, cy),
        Offset(rect.left + width * 0.42, cy),
        Paint()
          ..strokeWidth = math.max(0.8, loopH * 0.12)
          ..color = m.secondaryLight.withValues(alpha: 0.45),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Backdrop layer: ambient light, contact shadow and rear frame pieces.
// ---------------------------------------------------------------------------

class HourglassBackdropPainter extends CustomPainter {
  HourglassBackdropPainter({required this.theme});
  final HourglassTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final g = theme.geometryFor(size.width);
    final layout = _FrameLayout.of(theme, g);
    _drawAmbient(canvas, g, theme);
    _drawContactShadow(canvas, g, theme, layout);
    if (theme.frameStyle == HourglassFrameDesign.slimRods) {
      // Rear centre rod of the Ocean frame sits behind the glass.
      final rodHalf = g.width * 0.0065;
      final rodRect = Rect.fromLTRB(
        g.cx - rodHalf,
        layout.topCenterY,
        g.cx + rodHalf,
        layout.bottomCenterY,
      );
      final rodPath = Path()
        ..addRRect(RRect.fromRectAndRadius(rodRect, Radius.circular(rodHalf)));
      _drawBrushedMetal(
        canvas,
        rodPath,
        rodRect,
        theme,
        vertical: true,
        streaks: 4,
      );
      canvas.drawRect(
        rodRect,
        Paint()..color = theme.materials.frameShadow.withValues(alpha: 0.32),
      );
      _outlinePath(
        canvas,
        rodPath,
        theme.materials.frameEdge,
        width: 1.0,
        alpha: 0.55,
      );
    }
  }

  void _drawAmbient(Canvas canvas, HourglassGeometry g, HourglassTheme theme) {
    final center = Offset(g.cx - g.width * 0.18, g.midY - g.height * 0.12);
    final radius = g.width * 0.62;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            theme.accent.withValues(alpha: 0.16),
            theme.accent.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _drawContactShadow(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout layout,
  ) {
    final shadowCenter = Offset(
      g.cx + layout.shadowHalfWidth * 0.08,
      layout.shadowCenterY,
    );
    final outerRect = Rect.fromCenter(
      center: shadowCenter,
      width: layout.shadowHalfWidth * 2.65,
      height: g.height * 0.062,
    );
    canvas.drawOval(
      outerRect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            theme.shadowColor.withValues(alpha: 0.46),
            theme.shadowColor.withValues(alpha: 0.20),
            theme.shadowColor.withValues(alpha: 0.06),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.52, 0.82, 1.0],
        ).createShader(outerRect),
    );
    final coreRect = Rect.fromCenter(
      center: shadowCenter,
      width: layout.shadowHalfWidth * 1.75,
      height: g.height * 0.026,
    );
    canvas.drawOval(
      coreRect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            theme.shadowColor.withValues(alpha: 0.42),
            theme.shadowColor.withValues(alpha: 0.0),
          ],
        ).createShader(coreRect),
    );
  }

  @override
  bool shouldRepaint(covariant HourglassBackdropPainter oldDelegate) {
    return oldDelegate.theme != theme;
  }
}

// ---------------------------------------------------------------------------
// Front layer: static glass tint/thickness/reflections and structural frame.
// ---------------------------------------------------------------------------

class HourglassFrontPainter extends CustomPainter {
  HourglassFrontPainter({required this.theme});
  final HourglassTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final g = theme.geometryFor(size.width);
    final layout = _FrameLayout.of(theme, g);
    _drawGlassOverlay(canvas, g, theme);
    switch (theme.frameStyle) {
      case HourglassFrameDesign.turnedWalnut:
        _drawClassicFrame(canvas, g, theme, layout);
        break;
      case HourglassFrameDesign.slimRods:
        _drawOceanFrame(canvas, g, theme, layout);
        break;
      case HourglassFrameDesign.bambooRope:
        _drawForestFrame(canvas, g, theme, layout);
        break;
      case HourglassFrameDesign.roseGoldArms:
        _drawRoseFrame(canvas, g, theme, layout);
        break;
      case HourglassFrameDesign.angularObsidian:
        _drawObsidianFrame(canvas, g, theme, layout);
        break;
      case HourglassFrameDesign.brassMarble:
        _drawRoyalFrame(canvas, g, theme, layout);
        break;
    }
  }

  void _drawGlassOverlay(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
  ) {
    final path = g.glassPath;
    final m = theme.materials;
    final rect = Rect.fromLTRB(g.cx - g.bulbW, g.topY, g.cx + g.bulbW, g.botY);
    final tint = theme.glassTint;
    final alpha = theme.glassAlpha;

    // Tint gradient, lit from the upper left.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(
              tint,
              Colors.white,
              0.25,
            )!.withValues(alpha: (alpha * 1.35).clamp(0.0, 1.0)),
            tint.withValues(alpha: alpha),
            Color.lerp(
              tint,
              theme.glassEdgeDark,
              0.35,
            )!.withValues(alpha: (alpha * 1.12).clamp(0.0, 1.0)),
          ],
          stops: const <double>[0.0, 0.46, 1.0],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipPath(path);

    // Glass wall thickness: wide inner stroke viewed through the front wall.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = g.width * 0.052
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.glassEdgeLight.withValues(alpha: 0.40),
            tint.withValues(alpha: 0.05),
            theme.glassEdgeDark.withValues(alpha: 0.42),
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = g.width * 0.013
        ..color = theme.glassEdgeLight.withValues(
          alpha: (0.18 + 0.24 * m.reflectionStrength).clamp(0.0, 1.0),
        ),
    );

    // Curved reflections following the real glass profile.
    final leftUpper = _contourPath(g, upper: true, left: true, factor: 0.66);
    final leftUpperSoft = _contourPath(
      g,
      upper: true,
      left: true,
      factor: 0.54,
    );
    final rightLower = _contourPath(g, upper: false, left: false, factor: 0.62);
    final reflectionAlpha = (0.22 + 0.28 * m.reflectionStrength).clamp(
      0.0,
      0.8,
    );
    canvas.drawPath(
      leftUpper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g.width * 0.016
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            m.reflection.withValues(alpha: reflectionAlpha),
            m.reflection.withValues(alpha: reflectionAlpha * 0.35),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.62, 1.0],
        ).createShader(rect),
    );
    canvas.drawPath(
      leftUpperSoft,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g.width * 0.006
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            m.reflection.withValues(alpha: reflectionAlpha * 0.55),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      rightLower,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g.width * 0.014
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.transparent,
            m.reflection.withValues(alpha: reflectionAlpha * 0.42),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(rect),
    );

    // Soft upper-left hotspot on the glass shoulder.
    final topHalf = g.halfWidthAt(g.topY + g.glassHeight * 0.07);
    final spotCenter = Offset(
      g.cx - topHalf * 0.38,
      g.topY + g.glassHeight * 0.075,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: spotCenter,
        width: math.max(4.0, topHalf * 0.62),
        height: math.max(2.2, g.glassHeight * 0.022),
      ),
      Paint()
        ..color = m.reflection.withValues(
          alpha: (0.14 + 0.26 * m.reflectionStrength).clamp(0.0, 0.75),
        ),
    );

    switch (theme.style) {
      case HourglassThemeStyle.royal:
        _drawCrystalFacets(canvas, g, theme, rect);
        break;
      case HourglassThemeStyle.rose:
        _drawRoseShimmer(canvas, g, theme, rect);
        break;
      case HourglassThemeStyle.ocean:
        _drawOceanGlassArc(canvas, g, theme, rect);
        break;
      case HourglassThemeStyle.obsidian:
        _drawObsidianGlassSliver(canvas, g, theme, rect);
        break;
      case HourglassThemeStyle.classicAmber:
      case HourglassThemeStyle.forest:
        break;
    }
    canvas.restore();

    // Crisp outer glass edge (dark refraction line + light inner edge).
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = math.max(1.1, g.width * 0.006)
        ..color = theme.glassEdgeDark.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = math.max(0.7, g.width * 0.0028)
        ..color = theme.glassEdgeLight.withValues(alpha: 0.30),
    );
  }

  Path _contourPath(
    HourglassGeometry g, {
    required bool upper,
    required bool left,
    required double factor,
  }) {
    const steps = 18;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = upper
          ? g.topY + (g.neckTopY - g.topY) * t
          : g.neckBottomY + (g.botY - g.neckBottomY) * t;
      final x = g.cx + (left ? -1 : 1) * g.halfWidthAt(y) * factor;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path;
  }

  void _drawCrystalFacets(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    Rect rect,
  ) {
    final white = theme.materials.reflection;
    // Sharp diagonal crystal reflections clipped to the glass path.
    final facet = Path()
      ..moveTo(g.cx - g.bulbW * 0.72, g.topY)
      ..lineTo(g.cx - g.bulbW * 0.34, g.topY)
      ..lineTo(g.cx + g.bulbW * 0.16, g.neckTopY)
      ..lineTo(g.cx - g.bulbW * 0.20, g.neckTopY)
      ..close();
    canvas.drawPath(facet, Paint()..color = white.withValues(alpha: 0.19));
    canvas.drawLine(
      Offset(g.cx - g.bulbW * 0.34, g.topY),
      Offset(g.cx + g.bulbW * 0.16, g.neckTopY),
      Paint()
        ..strokeWidth = math.max(1.0, g.width * 0.0045)
        ..color = white.withValues(alpha: 0.58),
    );

    final lowerFacet = Path()
      ..moveTo(g.cx + g.bulbW * 0.36, g.neckBottomY)
      ..lineTo(g.cx + g.bulbW * 0.72, g.botY)
      ..lineTo(g.cx + g.bulbW * 0.46, g.botY)
      ..lineTo(g.cx + g.bulbW * 0.20, g.neckBottomY)
      ..close();
    canvas.drawPath(lowerFacet, Paint()..color = white.withValues(alpha: 0.14));
    canvas.drawLine(
      Offset(g.cx + g.bulbW * 0.36, g.neckBottomY),
      Offset(g.cx + g.bulbW * 0.72, g.botY),
      Paint()
        ..strokeWidth = math.max(0.9, g.width * 0.0035)
        ..color = white.withValues(alpha: 0.46),
    );
    // Narrow prism glint near the neck.
    canvas.drawLine(
      Offset(g.cx - g.neckW * 1.1, g.neckTopY + g.glassHeight * 0.04),
      Offset(g.cx - g.neckW * 1.1, g.neckBottomY - g.glassHeight * 0.04),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(0.8, g.width * 0.003)
        ..color = white.withValues(alpha: 0.35),
    );
  }

  void _drawRoseShimmer(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    Rect rect,
  ) {
    final pinkWhite = Color.lerp(
      theme.materials.reflection,
      theme.sandHighlight,
      0.35,
    )!;
    canvas.drawPath(
      _contourPath(g, upper: true, left: false, factor: 0.56),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g.width * 0.010
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.transparent,
            pinkWhite.withValues(alpha: 0.36),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ).createShader(rect),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(g.cx - g.bulbW * 0.30, g.topY + g.glassHeight * 0.16),
        width: g.bulbW * 0.16,
        height: g.glassHeight * 0.018,
      ),
      Paint()..color = pinkWhite.withValues(alpha: 0.26),
    );
  }

  void _drawOceanGlassArc(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    Rect rect,
  ) {
    final pale = Color.lerp(
      theme.materials.reflection,
      theme.materials.glassTint,
      0.4,
    )!;
    final arcRect = Rect.fromCenter(
      center: Offset(g.cx + g.bulbW * 0.30, g.topY + g.glassHeight * 0.26),
      width: g.bulbW * 0.62,
      height: g.glassHeight * 0.12,
    );
    canvas.drawArc(
      arcRect,
      math.pi * 1.12,
      math.pi * 0.52,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g.width * 0.006
        ..color = pale.withValues(alpha: 0.30),
    );
  }

  void _drawObsidianGlassSliver(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    Rect rect,
  ) {
    final sliver = Path()
      ..moveTo(g.cx - g.bulbW * 0.62, g.topY)
      ..lineTo(g.cx - g.bulbW * 0.42, g.topY)
      ..lineTo(g.cx - g.bulbW * 0.14, g.neckTopY)
      ..lineTo(g.cx - g.bulbW * 0.30, g.neckTopY)
      ..close();
    canvas.drawPath(
      sliver,
      Paint()..color = theme.materials.reflection.withValues(alpha: 0.12),
    );
    canvas.drawLine(
      Offset(g.cx + g.bulbW * 0.18, g.neckBottomY),
      Offset(g.cx + g.bulbW * 0.52, g.botY),
      Paint()
        ..strokeWidth = math.max(0.8, g.width * 0.003)
        ..color = theme.materials.reflection.withValues(alpha: 0.18),
    );
  }

  // --- Classic Amber: turned walnut posts and caps -------------------------

  void _drawClassicFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;
    final postTop = l.topCenterY;
    final postBottom = l.bottomCenterY;

    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      final rect = Rect.fromLTRB(
        x - l.postWidth / 2,
        postTop,
        x + l.postWidth / 2,
        postBottom,
      );
      final postPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(l.postWidth * 0.38)),
        );
      _drawWoodSurface(
        canvas,
        postPath,
        rect,
        theme,
        vertical: true,
        grainLines: 5,
        sheen: 0.55,
      );
      _outlinePath(canvas, postPath, m.frameEdge, width: 1.4, alpha: 0.42);

      // Turned collars/beads along each post.
      for (final frac in const <double>[0.14, 0.5, 0.86]) {
        final y = postTop + (postBottom - postTop) * frac;
        final ringRect = Rect.fromCenter(
          center: Offset(x, y),
          width: l.postWidth * 1.24,
          height: g.height * 0.022,
        );
        final ringPath = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              ringRect,
              Radius.circular(l.postWidth * 0.25),
            ),
          );
        _drawWoodSurface(
          canvas,
          ringPath,
          ringRect,
          theme,
          vertical: false,
          grainLines: 2,
          sheen: 0.75,
        );
        _outlinePath(canvas, ringPath, m.frameEdge, width: 1.1, alpha: 0.45);
        canvas.drawLine(
          Offset(ringRect.left + ringRect.width * 0.12, ringRect.top + 1.2),
          Offset(ringRect.right - ringRect.width * 0.18, ringRect.top + 1.2),
          Paint()
            ..strokeWidth = 1.0
            ..color = m.frameHighlight.withValues(alpha: 0.45),
        );
      }
    }

    for (final isTop in <bool>[true, false]) {
      final cy = isTop ? l.topCenterY : l.bottomCenterY;
      final capW = isTop ? l.topWidth : l.bottomWidth;
      final capH = l.capHeight;
      // Main turned cap slab.
      final slabRect = Rect.fromCenter(
        center: Offset(g.cx, cy),
        width: capW,
        height: capH * 0.62,
      );
      final slabPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(slabRect, Radius.circular(capH * 0.28)),
        );
      _drawWoodSurface(
        canvas,
        slabPath,
        slabRect,
        theme,
        vertical: false,
        grainLines: 6,
        sheen: 0.7,
      );
      _outlinePath(canvas, slabPath, m.frameEdge, width: 1.4, alpha: 0.45);

      // Moulded lip on the glass-facing side.
      final lipCy = cy + (isTop ? capH * 0.32 : -capH * 0.32);
      final lipRect = Rect.fromCenter(
        center: Offset(g.cx, lipCy),
        width: capW * 0.84,
        height: capH * 0.30,
      );
      final lipPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(lipRect, Radius.circular(capH * 0.14)),
        );
      _drawWoodSurface(
        canvas,
        lipPath,
        lipRect,
        theme,
        vertical: false,
        grainLines: 4,
        sheen: 0.35,
      );
      _outlinePath(canvas, lipPath, m.frameEdge, width: 1.2, alpha: 0.50);

      // Turned crown on the outer side.
      final crownCy = cy + (isTop ? -capH * 0.30 : capH * 0.30);
      final crownRect = Rect.fromCenter(
        center: Offset(g.cx, crownCy),
        width: capW * 0.90,
        height: capH * 0.42,
      );
      final crownPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(crownRect, Radius.circular(capH * 0.18)),
        );
      _drawWoodSurface(
        canvas,
        crownPath,
        crownRect,
        theme,
        vertical: false,
        grainLines: 5,
        sheen: 0.85,
      );
      _outlinePath(canvas, crownPath, m.frameEdge, width: 1.2, alpha: 0.42);

      // Turned end face with growth rings (upper face lit from top-left).
      final faceRect = Rect.fromCenter(
        center: Offset(g.cx, isTop ? cy - capH * 0.42 : cy + capH * 0.42),
        width: capW * 0.74,
        height: capH * 0.24,
      );
      canvas.save();
      canvas.translate(faceRect.center.dx, faceRect.center.dy);
      final facePath = Path()
        ..addOval(
          faceRect.shift(Offset(-faceRect.center.dx, -faceRect.center.dy)),
        );
      canvas.drawPath(
        facePath,
        _linearPaint(
          faceRect.shift(Offset(-faceRect.center.dx, -faceRect.center.dy)),
          <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
          stops: const <double>[0, 0.25, 0.65, 1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
      for (final scale in const <double>[0.72, 0.46, 0.22]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: faceRect.width * scale,
            height: faceRect.height * scale,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = m.frameDark.withValues(alpha: 0.35),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: faceRect.width,
          height: faceRect.height,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = m.frameEdge.withValues(alpha: 0.45),
      );
      canvas.restore();
    }
  }

  // --- Ocean: brushed silver frame with three slim rods --------------------

  void _drawOceanFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;

    for (final isTop in <bool>[true, false]) {
      final cy = isTop ? l.topCenterY : l.bottomCenterY;
      final width = isTop ? l.topWidth : l.bottomWidth;
      final rect = Rect.fromCenter(
        center: Offset(g.cx, cy),
        width: width,
        height: l.capHeight,
      );
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(l.capHeight / 2)),
        );
      _drawBrushedMetal(
        canvas,
        path,
        rect,
        theme,
        vertical: false,
        streaks: 10,
      );
      _outlinePath(canvas, path, m.frameEdge, width: 1.2, alpha: 0.50);
      canvas.drawLine(
        Offset(rect.left + l.capHeight * 0.45, rect.top + 1.4),
        Offset(rect.right - l.capHeight * 0.45, rect.top + 1.4),
        Paint()
          ..strokeWidth = 1.1
          ..color = m.frameHighlight.withValues(alpha: 0.65),
      );
      // Tiny machined rivets where the three rods meet the bars.
      for (final rodX in <double>[-l.postCenterX, 0, l.postCenterX]) {
        final center = Offset(g.cx + rodX, cy);
        final r = l.postWidth * 0.62;
        canvas.drawCircle(center, r, Paint()..color = m.frameDark);
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.35, -0.4),
              colors: <Color>[m.frameHighlight, m.frameMid, m.frameDark],
            ).createShader(Rect.fromCircle(center: center, radius: r)),
        );
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9
            ..color = m.frameEdge.withValues(alpha: 0.55),
        );
      }
    }

    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      final rect = Rect.fromLTRB(
        x - l.postWidth / 2,
        l.topCenterY,
        x + l.postWidth / 2,
        l.bottomCenterY,
      );
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(l.postWidth / 2)),
        );
      _drawBrushedMetal(canvas, path, rect, theme, vertical: true, streaks: 7);
      _outlinePath(canvas, path, m.frameEdge, width: 1.0, alpha: 0.55);
      canvas.drawLine(
        Offset(rect.left + rect.width * 0.22, rect.top),
        Offset(rect.left + rect.width * 0.22, rect.bottom),
        Paint()
          ..strokeWidth = 1.0
          ..color = m.frameHighlight.withValues(alpha: 0.65),
      );
      // Machined collars at both rod ends.
      for (final y in <double>[
        l.topCenterY + l.capHeight * 0.52,
        l.bottomCenterY - l.capHeight * 0.52,
      ]) {
        final collar = Rect.fromCenter(
          center: Offset(x, y),
          width: l.postWidth * 1.55,
          height: g.height * 0.026,
        );
        final collarPath = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              collar,
              Radius.circular(l.postWidth * 0.45),
            ),
          );
        _drawBrushedMetal(
          canvas,
          collarPath,
          collar,
          theme,
          vertical: false,
          streaks: 4,
        );
        _outlinePath(canvas, collarPath, m.frameEdge, width: 0.9, alpha: 0.55);
      }
    }
  }

  // --- Forest: thick bamboo posts with joints and rope binding ------------

  void _drawForestFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;

    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      final rect = Rect.fromLTRB(
        x - l.postWidth / 2,
        l.topCenterY,
        x + l.postWidth / 2,
        l.bottomCenterY,
      );
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(l.postWidth * 0.28)),
        );
      _drawBambooPost(canvas, path, rect, theme, g);
    }

    // Thick bamboo crossbars.
    for (final isTop in <bool>[true, false]) {
      final cy = isTop ? l.topCenterY : l.bottomCenterY;
      final width = isTop ? l.topWidth : l.bottomWidth;
      final rect = Rect.fromCenter(
        center: Offset(g.cx, cy),
        width: width,
        height: l.capHeight,
      );
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(l.capHeight * 0.32)),
        );
      _drawBambooBar(canvas, path, rect, theme, g);
      _outlinePath(canvas, path, m.frameEdge, width: 1.4, alpha: 0.55);
    }

    // Rope bindings lashing the bamboo posts just inside each crossbar.
    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      _drawRopeBinding(
        canvas,
        Offset(x, l.topCenterY + l.capHeight * 0.72),
        l.postWidth * 1.24,
        g.height * 0.052,
        theme,
        3,
      );
      _drawRopeBinding(
        canvas,
        Offset(x, l.bottomCenterY - l.capHeight * 0.72),
        l.postWidth * 1.24,
        g.height * 0.052,
        theme,
        3,
      );
    }
  }

  void _drawBambooPost(
    Canvas canvas,
    Path path,
    Rect rect,
    HourglassTheme theme,
    HourglassGeometry g,
  ) {
    final m = theme.materials;
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      rect,
      _linearPaint(
        rect,
        <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
        stops: const <double>[0, 0.16, 0.58, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    for (var i = 0; i < 4; i++) {
      final x = rect.left + rect.width * (0.18 + i * 0.21);
      canvas.drawLine(
        Offset(x, rect.top),
        Offset(x, rect.bottom),
        Paint()
          ..strokeWidth = math.max(0.7, rect.width * 0.018)
          ..color = (i.isEven ? m.frameDark : m.frameHighlight).withValues(
            alpha: 0.16,
          ),
      );
    }
    canvas.restore();
    _outlinePath(canvas, path, m.frameEdge, width: 1.4, alpha: 0.45);

    // Bamboo joints: slightly bulging culm nodes with a dark ring.
    for (final frac in const <double>[0.24, 0.52, 0.78]) {
      final y = rect.top + rect.height * frac;
      final nodeRect = Rect.fromCenter(
        center: Offset(rect.center.dx, y),
        width: rect.width * 1.08,
        height: g.height * 0.023,
      );
      final nodePath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            nodeRect,
            Radius.circular(nodeRect.height * 0.45),
          ),
        );
      canvas.drawPath(
        nodePath,
        _linearPaint(
          nodeRect,
          <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
          stops: const <double>[0, 0.2, 0.58, 1],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      );
      _outlinePath(canvas, nodePath, m.frameEdge, width: 1.1, alpha: 0.55);
      canvas.drawLine(
        Offset(nodeRect.left + 2, y + nodeRect.height * 0.12),
        Offset(nodeRect.right - 2, y + nodeRect.height * 0.12),
        Paint()
          ..strokeWidth = 1.2
          ..color = m.frameEdge.withValues(alpha: 0.55),
      );
    }
  }

  void _drawBambooBar(
    Canvas canvas,
    Path path,
    Rect rect,
    HourglassTheme theme,
    HourglassGeometry g,
  ) {
    final m = theme.materials;
    _drawWoodSurface(
      canvas,
      path,
      rect,
      theme,
      vertical: false,
      grainLines: 6,
      sheen: 0.6,
    );
    // Crossbar node bands make it read as a split bamboo culm.
    for (final frac in const <double>[0.25, 0.75]) {
      final x = rect.left + rect.width * frac;
      canvas.save();
      canvas.clipPath(path);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, rect.center.dy),
          width: rect.width * 0.022,
          height: rect.height,
        ),
        Paint()..color = m.frameEdge.withValues(alpha: 0.28),
      );
      canvas.drawLine(
        Offset(x + rect.width * 0.014, rect.top),
        Offset(x + rect.width * 0.014, rect.bottom),
        Paint()
          ..strokeWidth = 1.1
          ..color = m.frameHighlight.withValues(alpha: 0.36),
      );
      canvas.restore();
    }
  }

  // --- Rose: polished rose gold curved arms and round caps -----------------

  void _drawRoseFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;
    final r = l.roundCapRadius;

    for (final sign in <double>[-1, 1]) {
      final start = Offset(g.cx + sign * r * 0.68, l.topCenterY + r * 0.42);
      final end = Offset(g.cx + sign * r * 0.68, l.bottomCenterY - r * 0.42);
      final arm = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          g.cx + sign * g.width * 0.475,
          g.height * 0.25,
          g.cx + sign * g.width * 0.475,
          g.height * 0.75,
          end.dx,
          end.dy,
        );
      canvas.drawPath(
        arm,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = g.width * 0.023
          ..color = m.frameDark.withValues(alpha: 0.75),
      );
      canvas.drawPath(
        arm,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = g.width * 0.018
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              m.frameHighlight,
              m.frameLight,
              m.frameMid,
              m.frameDark,
              m.frameLight,
            ],
            stops: const <double>[0, 0.16, 0.42, 0.78, 1],
          ).createShader(Rect.fromLTWH(0, 0, g.width, g.height)),
      );
      for (final metric in arm.computeMetrics()) {
        final upper = metric.extractPath(0, metric.length * 0.42);
        canvas.drawPath(
          upper,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = g.width * 0.0052
            ..color = Colors.white.withValues(alpha: 0.62),
        );
        final lower = metric.extractPath(
          metric.length * 0.68,
          metric.length * 0.88,
        );
        canvas.drawPath(
          lower,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = g.width * 0.0038
            ..color = m.frameLight.withValues(alpha: 0.55),
        );
      }

      // Small polished joint where the arm meets each round cap.
      for (final center in <Offset>[
        Offset(g.cx + sign * r * 0.68, l.topCenterY + r * 0.42),
        Offset(g.cx + sign * r * 0.68, l.bottomCenterY - r * 0.42),
      ]) {
        canvas.drawCircle(
          center,
          r * 0.16,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.35, -0.4),
              colors: <Color>[m.frameHighlight, m.frameMid, m.frameDark],
            ).createShader(Rect.fromCircle(center: center, radius: r * 0.16)),
        );
        canvas.drawCircle(
          center,
          r * 0.16,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = m.frameEdge.withValues(alpha: 0.5),
        );
      }
    }

    for (final cy in <double>[l.topCenterY, l.bottomCenterY]) {
      final center = Offset(g.cx, cy);
      final rect = Rect.fromCircle(center: center, radius: r);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.42),
            radius: 1.08,
            colors: <Color>[
              m.frameHighlight,
              m.frameLight,
              m.frameMid,
              m.frameDark,
            ],
            stops: const <double>[0.0, 0.16, 0.56, 1.0],
          ).createShader(rect),
      );
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.width * 0.006
          ..color = m.frameEdge.withValues(alpha: 0.58),
      );
      canvas.drawCircle(
        center,
        r * 0.78,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.width * 0.0025
          ..color = m.frameMid.withValues(alpha: 0.42),
      );
      // Sharp polished-metal specular crescent at upper-left.
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.70),
        math.pi * 1.04,
        math.pi * 0.46,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = g.width * 0.008
          ..color = Colors.white.withValues(alpha: 0.78),
      );
      canvas.save();
      canvas.translate(center.dx - r * 0.38, center.dy - r * 0.42);
      canvas.rotate(-0.5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 0.56, height: r * 0.23),
        Paint()..color = Colors.white.withValues(alpha: 0.86),
      );
      canvas.restore();
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.82),
        math.pi * 0.06,
        math.pi * 0.34,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = g.width * 0.005
          ..color = m.frameDark.withValues(alpha: 0.38),
      );
    }
  }

  // --- Obsidian: angular matte black metal with gold edges -----------------

  void _drawObsidianFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;
    final goldRect = Rect.fromLTWH(0, 0, g.width, g.height);
    Paint goldStroke(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[m.secondaryLight, m.secondaryMid, m.secondaryDark],
        stops: const <double>[0, 0.45, 1],
      ).createShader(goldRect);

    // Angular side columns.
    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      final half = l.postWidth / 2;
      final cut = l.postWidth * 0.36;
      final top = l.topCenterY;
      final bottom = l.bottomCenterY;
      final pillar = Path()
        ..moveTo(x - half + cut, top)
        ..lineTo(x + half - cut, top)
        ..lineTo(x + half, top + cut)
        ..lineTo(x + half, bottom - cut)
        ..lineTo(x + half - cut, bottom)
        ..lineTo(x - half + cut, bottom)
        ..lineTo(x - half, bottom - cut)
        ..lineTo(x - half, top + cut)
        ..close();
      _drawMatteMetal(
        canvas,
        pillar,
        Rect.fromLTRB(x - half, top, x + half, bottom),
        theme,
      );
      canvas.drawPath(pillar, goldStroke(math.max(1.2, g.width * 0.0068)));
      canvas.drawLine(
        Offset(x + sign * half * 0.48, top + cut),
        Offset(x + sign * half * 0.48, bottom - cut),
        Paint()
          ..strokeWidth = math.max(1.0, g.width * 0.0034)
          ..color = m.secondaryMid.withValues(alpha: 0.62),
      );
      for (final y in <double>[top, bottom]) {
        final center = Offset(x, y);
        final rr = l.postWidth * 0.24;
        canvas.drawCircle(
          center,
          rr,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.35, -0.4),
              colors: <Color>[
                m.secondaryLight,
                m.secondaryMid,
                m.secondaryDark,
              ],
            ).createShader(Rect.fromCircle(center: center, radius: rr)),
        );
      }
    }

    for (final isTop in <bool>[true, false]) {
      final cy = isTop ? l.topCenterY : l.bottomCenterY;
      final width = isTop ? l.topWidth : l.bottomWidth;
      final rect = Rect.fromCenter(
        center: Offset(g.cx, cy),
        width: width,
        height: l.capHeight,
      );
      final cut = l.capHeight * 0.34;
      final cap = _chamferedRectPath(rect, cut);
      _drawMatteMetal(canvas, cap, rect, theme);
      canvas.drawPath(cap, goldStroke(math.max(1.3, g.width * 0.0072)));
      // Inner bevel facet line.
      final inner = _chamferedRectPath(
        rect.deflate(g.width * 0.014),
        cut * 0.88,
      );
      canvas.drawPath(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = m.frameHighlight.withValues(alpha: 0.22),
      );
      // Gold inlay bar across the cap centre.
      final inlay = Rect.fromCenter(
        center: Offset(g.cx, cy),
        width: width * 0.40,
        height: l.capHeight * 0.15,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(inlay, Radius.circular(inlay.height / 2)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[m.secondaryLight, m.secondaryMid, m.secondaryDark],
          ).createShader(inlay),
      );
      // Bevel highlight on the light-facing top edge.
      canvas.drawLine(
        Offset(rect.left + cut + 3, rect.top + 1.5),
        Offset(rect.right - cut - 3, rect.top + 1.5),
        Paint()
          ..strokeWidth = 1.2
          ..color = m.frameHighlight.withValues(alpha: isTop ? 0.30 : 0.18),
      );
    }
  }

  // --- Royal: carved brass columns and stepped marble bases ----------------

  void _drawRoyalFrame(
    Canvas canvas,
    HourglassGeometry g,
    HourglassTheme theme,
    _FrameLayout l,
  ) {
    final m = theme.materials;
    final w = g.width;
    final h = g.height;

    // Carved brass columns.
    for (final sign in <double>[-1, 1]) {
      final x = g.cx + sign * l.postCenterX;
      final shaftRect = Rect.fromLTRB(
        x - l.postWidth / 2,
        h * 0.13,
        x + l.postWidth / 2,
        h * 0.87,
      );
      final shaft = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            shaftRect,
            Radius.circular(l.postWidth * 0.28),
          ),
        );
      _drawBrassColumn(canvas, shaft, shaftRect, theme, g);
      _outlinePath(canvas, shaft, m.frameEdge, width: 1.2, alpha: 0.5);

      // Carved ring bands.
      for (final frac in const <double>[0.15, 0.5, 0.85]) {
        final y = shaftRect.top + shaftRect.height * frac;
        final bandRect = Rect.fromCenter(
          center: Offset(x, y),
          width: l.postWidth * 1.30,
          height: h * 0.027,
        );
        final band = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              bandRect,
              Radius.circular(l.postWidth * 0.25),
            ),
          );
        canvas.drawPath(
          band,
          _linearPaint(
            bandRect,
            <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
            stops: const <double>[0, 0.2, 0.58, 1],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
        _outlinePath(canvas, band, m.frameEdge, width: 1.0, alpha: 0.55);
        canvas.drawLine(
          Offset(bandRect.left + 2, bandRect.top + 1.1),
          Offset(bandRect.right - 2, bandRect.top + 1.1),
          Paint()
            ..strokeWidth = 0.9
            ..color = m.frameHighlight.withValues(alpha: 0.55),
        );
      }

      // Carved capital blocks where the shaft meets each marble plinth.
      for (final isTop in <bool>[true, false]) {
        final cy = isTop ? h * 0.137 : h * 0.863;
        final capRect = Rect.fromCenter(
          center: Offset(x, cy),
          width: l.postWidth * 1.46,
          height: h * 0.030,
        );
        final cap = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              capRect,
              Radius.circular(l.postWidth * 0.18),
            ),
          );
        canvas.drawPath(
          cap,
          _linearPaint(
            capRect,
            <Color>[m.frameHighlight, m.frameLight, m.frameMid, m.frameDark],
            stops: const <double>[0, 0.18, 0.58, 1],
          ),
        );
        _outlinePath(canvas, cap, m.frameEdge, width: 1.0, alpha: 0.55);
      }
    }

    // Stepped marble cornice (top).
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.060),
        width: w * 0.78,
        height: h * 0.042,
      ),
      theme,
      seed: 1,
    );
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.098),
        width: w * 0.90,
        height: h * 0.040,
      ),
      theme,
      seed: 2,
    );
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.127),
        width: w * 0.84,
        height: h * 0.026,
      ),
      theme,
      seed: 3,
    );

    // Stepped marble base (bottom).
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.878),
        width: w * 0.76,
        height: h * 0.050,
      ),
      theme,
      seed: 4,
    );
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.918),
        width: w * 0.88,
        height: h * 0.044,
      ),
      theme,
      seed: 5,
    );
    _drawMarbleStep(
      canvas,
      Rect.fromCenter(
        center: Offset(g.cx, h * 0.953),
        width: w * 0.96,
        height: h * 0.036,
      ),
      theme,
      seed: 6,
    );
  }

  void _drawBrassColumn(
    Canvas canvas,
    Path path,
    Rect rect,
    HourglassTheme theme,
    HourglassGeometry g,
  ) {
    final m = theme.materials;
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      rect,
      _linearPaint(
        rect,
        <Color>[
          m.frameHighlight,
          m.frameLight,
          m.frameMid,
          m.frameDark,
          m.frameMid,
        ],
        stops: const <double>[0, 0.14, 0.42, 0.78, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    // Fluting: alternating dark groove and bright ridge lines.
    for (final frac in const <double>[0.24, 0.5, 0.76]) {
      final x = rect.left + rect.width * frac;
      canvas.drawLine(
        Offset(x, rect.top),
        Offset(x, rect.bottom),
        Paint()
          ..strokeWidth = math.max(1.0, rect.width * 0.075)
          ..color = m.frameDark.withValues(alpha: 0.34),
      );
      canvas.drawLine(
        Offset(x + rect.width * 0.075, rect.top),
        Offset(x + rect.width * 0.075, rect.bottom),
        Paint()
          ..strokeWidth = math.max(0.7, rect.width * 0.04)
          ..color = m.frameHighlight.withValues(alpha: 0.34),
      );
    }
    // Sharp polished highlight on the upper-left side.
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.11, rect.top),
      Offset(rect.left + rect.width * 0.11, rect.bottom),
      Paint()
        ..strokeWidth = math.max(1.0, rect.width * 0.07)
        ..color = Colors.white.withValues(alpha: 0.48),
    );
    canvas.restore();
  }

  void _drawMarbleStep(
    Canvas canvas,
    Rect rect,
    HourglassTheme theme, {
    required int seed,
  }) {
    final m = theme.materials;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.max(1.5, rect.height * 0.22)),
        ),
      );
    _drawMarble(canvas, path, rect, theme, seed: seed);
    _outlinePath(canvas, path, m.secondaryDark, width: 1.2, alpha: 0.65);
    // Polished bevel edges.
    canvas.drawLine(
      Offset(rect.left + rect.height * 0.20, rect.top + 1.2),
      Offset(rect.right - rect.height * 0.20, rect.top + 1.2),
      Paint()
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.64),
    );
    canvas.drawLine(
      Offset(rect.left + 1.2, rect.bottom - 1.6),
      Offset(rect.right - 1.2, rect.bottom - 1.6),
      Paint()
        ..strokeWidth = 1.2
        ..color = m.secondaryDark.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant HourglassFrontPainter oldDelegate) {
    return oldDelegate.theme != theme;
  }
}

// ---------------------------------------------------------------------------
// Dynamic sand layer: only this layer repaints every animation frame.
// ---------------------------------------------------------------------------

class HourglassSandPainter extends CustomPainter {
  HourglassSandPainter({
    required this.theme,
    required this.grains,
    required this.progress,
  });

  final HourglassTheme theme;
  final List<HourglassSandGrain> grains;
  final double progress;

  HourglassGeometry? _cachedGeometry;
  double? _cachedWidth;
  HourglassTheme? _cachedTheme;
  double? _cachedProgress;
  Path? _upperSand;
  Path? _lowerSand;
  HourglassPileMetrics? _pile;

  @override
  void paint(Canvas canvas, Size size) {
    if (_cachedGeometry == null ||
        _cachedWidth != size.width ||
        _cachedTheme != theme) {
      _cachedGeometry = theme.geometryFor(size.width);
      _cachedWidth = size.width;
      _cachedTheme = theme;
      _cachedProgress = null;
    }
    final g = _cachedGeometry!;
    final rawP = progress.clamp(0.0, 1.0);
    if (_cachedProgress != rawP) {
      _cachedProgress = rawP;
      _upperSand = g.upperSandPath(rawP);
      _lowerSand = g.lowerSandPath(rawP);
      _pile = g.pileMetrics(rawP);
    }
    final upperSand = _upperSand ?? Path();
    final lowerSand = _lowerSand ?? Path();
    final pile = _pile ?? g.pileMetrics(rawP);

    // Exact theme glass outline clips every solid and falling grain.
    canvas.save();
    canvas.clipPath(g.glassPath);
    _drawUpperSand(canvas, g, rawP, upperSand);
    _drawLowerSand(canvas, g, rawP, lowerSand, pile);
    _drawStream(canvas, g, rawP, pile);
    _drawGrains(canvas);
    canvas.restore();
  }

  void _drawUpperSand(
    Canvas canvas,
    HourglassGeometry g,
    double progress,
    Path path,
  ) {
    if (progress <= 0.002 || path.computeMetrics().isEmpty) return;
    final rect = Rect.fromLTRB(
      g.cx - g.bulbW,
      g.topY,
      g.cx + g.bulbW,
      g.neckTopY,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.sandHighlight,
            theme.sand,
            theme.sandDark,
            theme.sandShadow,
          ],
          stops: const <double>[0.0, 0.30, 0.72, 1.0],
        ).createShader(rect),
    );
    // Bright upper-left sand surface edge, clipped to the glass.
    final surface = Path();
    var started = false;
    for (double x = g.cx - g.bulbW; x <= g.cx + g.bulbW; x += 2) {
      final y = g.upperSurfaceY(x, progress);
      if (!g.containsPoint(x, y, margin: 0.5)) {
        if (started) break;
        continue;
      }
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
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.3
        ..color = Colors.white.withValues(alpha: 0.20),
    );
    // Soft warm glint band for shimmering/glinting sands.
    if (theme.sandTexture == HourglassSandTexture.fineShimmer ||
        theme.sandTexture == HourglassSandTexture.volcanicGlint ||
        theme.sandTexture == HourglassSandTexture.royalPurple) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.center,
            colors: <Color>[
              theme.sandGlint.withValues(alpha: 0.12),
              Colors.transparent,
            ],
          ).createShader(rect),
      );
    }
  }

  void _drawLowerSand(
    Canvas canvas,
    HourglassGeometry g,
    double progress,
    Path path,
    HourglassPileMetrics pile,
  ) {
    if (pile.peakY >= g.botY - 0.5 || path.computeMetrics().isEmpty) return;
    final rect = Rect.fromLTRB(
      g.cx - g.bulbW,
      pile.peakY,
      g.cx + g.bulbW,
      g.botY,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.sandHighlight,
            theme.sand,
            theme.sandDark,
            theme.sandShadow,
          ],
          stops: const <double>[0.0, 0.28, 0.70, 1.0],
        ).createShader(rect),
    );
    canvas.drawPath(
      Path()
        ..moveTo(
          g.cx - g.bulbW * 0.22,
          pile.peakY + (g.botY - pile.peakY) * 0.22,
        )
        ..quadraticBezierTo(
          g.cx,
          pile.peakY - 1.0,
          g.cx + g.bulbW * 0.14,
          pile.peakY + (g.botY - pile.peakY) * 0.28,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.16),
    );
    if (theme.sandTexture == HourglassSandTexture.fineShimmer ||
        theme.sandTexture == HourglassSandTexture.royalPurple) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              theme.sandGlint.withValues(alpha: 0.12),
              Colors.transparent,
            ],
          ).createShader(rect),
      );
    }
  }

  void _drawStream(
    Canvas canvas,
    HourglassGeometry g,
    double progress,
    HourglassPileMetrics pile,
  ) {
    if (progress <= 0.01 || progress >= 0.995) return;
    final startY = g.upperSurfaceY(g.cx, progress) + 1.5;
    final endY = (pile.peakY - 1.0).clamp(startY + 4, g.botY - 2);
    if (endY <= startY) return;
    const steps = 18;
    final core = Path();
    final halfWidth = math.max(1.2, g.neckW * 0.55);
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = startY + (endY - startY) * t;
      final w = halfWidth * (0.9 - 0.45 * t);
      if (i == 0) {
        core.moveTo(g.cx - w, y);
      } else {
        core.lineTo(g.cx - w, y);
      }
    }
    for (var i = steps; i >= 0; i--) {
      final t = i / steps;
      final y = startY + (endY - startY) * t;
      final w = halfWidth * (0.9 - 0.45 * t);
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
            theme.sandHighlight.withValues(alpha: 0.42),
            theme.sand.withValues(alpha: 0.24),
            theme.sand.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.72, 1.0],
        ).createShader(Rect.fromLTRB(g.cx - 3, startY, g.cx + 3, endY)),
    );
  }

  void _drawGrains(Canvas canvas) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final grain in grains) {
      paint.color = grain.color;
      switch (grain.kind) {
        case HourglassGrainKind.fleck:
          if (theme.sandTexture == HourglassSandTexture.beachShell) {
            // Tiny curved shell sliver.
            canvas.save();
            canvas.translate(grain.x, grain.y);
            canvas.rotate(grain.phase);
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset.zero,
                width: grain.radius * 2.6,
                height: grain.radius * 1.05,
              ),
              paint,
            );
            canvas.restore();
          } else {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(grain.x, grain.y),
                width: grain.radius * 2.25,
                height: grain.radius * 1.35,
              ),
              paint,
            );
          }
          break;
        case HourglassGrainKind.glint:
          final r = grain.radius;
          paint.color = grain.color.withValues(alpha: 0.9);
          canvas.drawCircle(Offset(grain.x, grain.y), r * 0.55, paint);
          final rayPaint = Paint()
            ..color = grain.color.withValues(alpha: 0.55)
            ..strokeWidth = math.max(0.5, r * 0.35)
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(
            Offset(grain.x - r * 2.1, grain.y),
            Offset(grain.x + r * 2.1, grain.y),
            rayPaint,
          );
          canvas.drawLine(
            Offset(grain.x, grain.y - r * 2.1),
            Offset(grain.x, grain.y + r * 2.1),
            rayPaint,
          );
          break;
        default:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(grain.x, grain.y),
              width: grain.radius * 2.0,
              height: grain.radius * (1.3 + 0.35 * math.sin(grain.phase)),
            ),
            paint,
          );
          break;
      }
    }
  }

  @override
  bool shouldRepaint(covariant HourglassSandPainter oldDelegate) {
    return oldDelegate.theme != theme ||
        oldDelegate.grains != grains ||
        oldDelegate.progress != progress;
  }
}

/// Live layer for the moving/falling sand stream.
///
/// This is the only painter wired to the per-frame repaint notifier; the static
/// frame, glass overlay and bulk sand are cached in separate RepaintBoundaries.
class HourglassFallingGrainsPainter extends CustomPainter {
  HourglassFallingGrainsPainter({
    required this.theme,
    required this.fallingGrains,
    super.repaint,
  });

  final HourglassTheme theme;
  final List<FallingGrain> fallingGrains;

  @override
  void paint(Canvas canvas, Size size) {
    if (fallingGrains.isEmpty) return;
    final g = theme.geometryFor(size.width);
    final palette = <Color>[
      theme.sandHighlight,
      theme.sand,
      theme.sandDark,
      theme.sandFleck,
      theme.sandGlint,
    ];
    final paint = Paint()..style = PaintingStyle.fill;
    canvas.save();
    canvas.clipPath(g.glassPath);
    for (final grain in fallingGrains) {
      if (!grain.active || grain.opacity <= 0.02) continue;
      final color = palette[grain.colorIndex % palette.length];
      paint.color = color.withValues(alpha: grain.opacity.clamp(0.0, 1.0));
      if (grain.colorIndex == 4) {
        canvas.drawCircle(Offset(grain.x, grain.y), grain.radius * 0.6, paint);
        final ray = Paint()
          ..color = paint.color
          ..strokeWidth = math.max(0.5, grain.radius * 0.3)
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(grain.x - grain.radius * 1.8, grain.y),
          Offset(grain.x + grain.radius * 1.8, grain.y),
          ray,
        );
        canvas.drawLine(
          Offset(grain.x, grain.y - grain.radius * 1.8),
          Offset(grain.x, grain.y + grain.radius * 1.8),
          ray,
        );
      } else {
        canvas.drawCircle(Offset(grain.x, grain.y), grain.radius, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HourglassFallingGrainsPainter oldDelegate) {
    return oldDelegate.theme != theme ||
        oldDelegate.fallingGrains != fallingGrains;
  }
}
