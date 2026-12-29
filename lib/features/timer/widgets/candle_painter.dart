import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus/features/timer/domain/candle_theme.dart';

/// Flame visibility state driven by the timer widget.
enum CandleFlameVisual { off, calm, flicker }

/// Resolved geometry for one candle stick in the current scene.
class CandleUnitLayout {
  const CandleUnitLayout({
    required this.index,
    required this.baseCenter,
    required this.baseY,
    required this.bodyWidth,
    required this.fullHeight,
    required this.currentHeight,
    required this.topY,
    required this.flameHeight,
    required this.flameWidth,
    required this.phase,
    required this.wickBase,
    required this.wickTop,
  });

  final int index;
  final Offset baseCenter;
  final double baseY;
  final double bodyWidth;
  final double fullHeight;
  final double currentHeight;
  final double topY;
  final double flameHeight;
  final double flameWidth;
  final double phase;
  final Offset wickBase;
  final Offset wickTop;

  double get left => baseCenter.dx - bodyWidth / 2;
  double get right => baseCenter.dx + bodyWidth / 2;
}

/// Resolved shape, holder anchors and flame positions for a candle theme.
class CandleSceneLayout {
  const CandleSceneLayout({
    required this.theme,
    required this.width,
    required this.height,
    required this.cx,
    required this.progress,
    required this.units,
  });

  final CandleTheme theme;
  final double width;
  final double height;
  final double cx;
  final double progress;
  final List<CandleUnitLayout> units;

  double get w => width;
  double get h => height;

  factory CandleSceneLayout.resolve(
    CandleTheme theme,
    double width,
    double progress,
  ) {
    final w = width;
    final h = width * 1.28;
    final cx = w / 2;
    final p = progress.clamp(0.0, 1.0);
    final units = <CandleUnitLayout>[];

    CandleUnitLayout unit({
      required int index,
      required double centerX,
      required double baseY,
      required double bodyWidth,
      required double fullHeight,
      required double currentHeight,
      required double topY,
      required double phase,
      Offset? wickBase,
      double wickFactor = 0.14,
      double minWick = 0.010,
    }) {
      final wb = wickBase ?? Offset(centerX, topY);
      final wickLen = math.max(h * minWick, bodyWidth * wickFactor);
      return CandleUnitLayout(
        index: index,
        baseCenter: Offset(centerX, baseY),
        baseY: baseY,
        bodyWidth: bodyWidth,
        fullHeight: fullHeight,
        currentHeight: currentHeight,
        topY: topY,
        flameHeight: bodyWidth * theme.flameHeightFactor,
        flameWidth: bodyWidth * theme.flameWidthFactor,
        phase: phase,
        wickBase: wb,
        wickTop: Offset(wb.dx, wb.dy - wickLen),
      );
    }

    switch (theme.shape) {
      case CandleShape.tallTaper:
        const bodyWidth = 0.185;
        final baseY = h * 0.735;
        final fullHeight = h * 0.52;
        final currentHeight = fullHeight * p;
        units.add(
          unit(
            index: 0,
            centerX: cx,
            baseY: baseY,
            bodyWidth: w * bodyWidth,
            fullHeight: fullHeight,
            currentHeight: currentHeight,
            topY: baseY - currentHeight,
            phase: 0.0,
            wickFactor: 0.14,
          ),
        );
        break;
      case CandleShape.widePillarWavy:
        const bodyWidth = 0.44;
        final baseY = h * 0.845;
        final fullHeight = h * 0.49;
        final currentHeight = fullHeight * p;
        units.add(
          unit(
            index: 0,
            centerX: cx,
            baseY: baseY,
            bodyWidth: w * bodyWidth,
            fullHeight: fullHeight,
            currentHeight: currentHeight,
            topY: baseY - currentHeight,
            phase: 0.7,
            wickFactor: 0.12,
          ),
        );
        break;
      case CandleShape.soyJar:
        const bodyWidth = 0.44;
        final baseY = h * 0.855;
        final fullHeight = h * 0.31;
        final currentHeight = fullHeight * (0.04 + 0.96 * p);
        units.add(
          unit(
            index: 0,
            centerX: cx,
            baseY: baseY,
            bodyWidth: w * bodyWidth,
            fullHeight: fullHeight,
            currentHeight: currentHeight,
            topY: baseY - currentHeight,
            phase: 1.1,
            wickFactor: 0.14,
            minWick: 0.014,
          ),
        );
        break;
      case CandleShape.roseSculpted:
        const bodyWidth = 0.46;
        final baseY = h * 0.842;
        final fullHeight = h * 0.31;
        final scale = 0.10 + 0.90 * p;
        final currentHeight = fullHeight * scale;
        final centerY = baseY - fullHeight * 0.52 * scale;
        final ry = fullHeight * 0.52 * scale;
        final wb = Offset(cx, centerY - ry * 0.42);
        units.add(
          unit(
            index: 0,
            centerX: cx,
            baseY: baseY,
            bodyWidth: w * bodyWidth,
            fullHeight: fullHeight,
            currentHeight: currentHeight,
            topY: centerY - ry,
            phase: 2.0,
            wickBase: wb,
            wickFactor: 0.09,
            minWick: 0.009,
          ),
        );
        break;
      case CandleShape.hexColumn:
        const bodyWidth = 0.30;
        final baseY = h * 0.815;
        final fullHeight = h * 0.45;
        final currentHeight = fullHeight * p;
        units.add(
          unit(
            index: 0,
            centerX: cx,
            baseY: baseY,
            bodyWidth: w * bodyWidth,
            fullHeight: fullHeight,
            currentHeight: currentHeight,
            topY: baseY - currentHeight,
            phase: 2.8,
            wickFactor: 0.10,
          ),
        );
        break;
      case CandleShape.candleCluster:
        const specs =
            <
              (
                double dx,
                double baseY,
                double bodyWidth,
                double height,
                double phase,
              )
            >[
              (-0.245, 0.655, 0.115, 0.335, 0.2),
              (0.0, 0.585, 0.125, 0.405, 1.7),
              (0.245, 0.705, 0.110, 0.265, 3.1),
            ];
        for (var i = 0; i < specs.length; i++) {
          final spec = specs[i];
          final baseY = h * spec.$2;
          final fullHeight = h * spec.$4;
          final currentHeight = fullHeight * p;
          units.add(
            unit(
              index: i,
              centerX: cx + w * spec.$1,
              baseY: baseY,
              bodyWidth: w * spec.$3,
              fullHeight: fullHeight,
              currentHeight: currentHeight,
              topY: baseY - currentHeight,
              phase: spec.$5,
              wickFactor: 0.15,
              minWick: 0.011,
            ),
          );
        }
        break;
    }

    return CandleSceneLayout(
      theme: theme,
      width: w,
      height: h,
      cx: cx,
      progress: p,
      units: units,
    );
  }
}

// ---------------------------------------------------------------------------
// Shared geometry helpers.
// ---------------------------------------------------------------------------

Path _jarOuterPath(CandleSceneLayout l) {
  final w = l.w;
  final h = l.h;
  return Path()..addRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(l.cx - w * 0.27, h * 0.48, l.cx + w * 0.27, h * 0.895),
      Radius.circular(w * 0.075),
    ),
  );
}

Path _jarInteriorPath(CandleSceneLayout l) {
  final w = l.w;
  final h = l.h;
  return Path()..addRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(l.cx - w * 0.252, h * 0.505, l.cx + w * 0.252, h * 0.878),
      Radius.circular(w * 0.065),
    ),
  );
}

Path _taperBodyPath(CandleUnitLayout u, CandleSceneLayout l) {
  final p = l.progress;
  final topWidth = u.bodyWidth * (1 - 0.22 * p);
  final leftTop = u.baseCenter.dx - topWidth / 2;
  final rightTop = u.baseCenter.dx + topWidth / 2;
  final path = Path()
    ..moveTo(leftTop, u.topY)
    ..lineTo(u.left, u.baseY)
    ..lineTo(u.right, u.baseY)
    ..lineTo(rightTop, u.topY)
    ..close();
  return path;
}

Path _wavyPillarBodyPath(CandleUnitLayout u, CandleSceneLayout l) {
  final path = Path();
  final steps = 18;
  final leftY = _wavyRimAt(u, l, u.left);
  path.moveTo(u.left, leftY);
  for (var i = 1; i <= steps; i++) {
    final x = u.left + (u.bodyWidth) * (i / steps);
    path.lineTo(x, _wavyRimAt(u, l, x));
  }
  path.lineTo(u.right, u.baseY);
  path.lineTo(u.left, u.baseY);
  path.close();
  return path;
}

double _wavyRimAt(CandleUnitLayout u, CandleSceneLayout l, double x) {
  final t = ((x - u.left) / u.bodyWidth).clamp(0.0, 1.0);
  final env = math.sin(t * math.pi);
  final wave =
      math.sin(t * math.pi * 4.0 + 0.4) * l.h * 0.016 * (0.65 + 0.35 * env);
  return u.topY + wave;
}

Path _hexSilhouette(CandleUnitLayout u, CandleSceneLayout l) {
  final half = u.bodyWidth / 2;
  final depth = u.bodyWidth * 0.28;
  final cx = u.baseCenter.dx;
  final cy = u.topY;
  return Path()
    ..moveTo(cx - half, cy)
    ..lineTo(cx - half * 0.5, cy - depth * 0.5)
    ..lineTo(cx + half * 0.5, cy - depth * 0.5)
    ..lineTo(cx + half, cy)
    ..lineTo(cx + half, u.baseY)
    ..lineTo(cx - half, u.baseY)
    ..close();
}

Path? _bodyClipForUnit(CandleUnitLayout u, CandleSceneLayout l) {
  switch (l.theme.shape) {
    case CandleShape.tallTaper:
      return _taperBodyPath(u, l);
    case CandleShape.widePillarWavy:
      return _wavyPillarBodyPath(u, l);
    case CandleShape.soyJar:
      return _jarInteriorPath(l);
    case CandleShape.hexColumn:
      return _hexSilhouette(u, l);
    case CandleShape.candleCluster:
      return _taperBodyPath(u, l);
    case CandleShape.roseSculpted:
      return null;
  }
}

double _dripStartY(CandleUnitLayout u, CandleSceneLayout l, double x) {
  switch (l.theme.shape) {
    case CandleShape.tallTaper:
      return u.topY + l.h * 0.004;
    case CandleShape.widePillarWavy:
      return _wavyRimAt(u, l, x) + l.h * 0.003;
    case CandleShape.hexColumn:
      return u.topY + u.bodyWidth * 0.14;
    case CandleShape.roseSculpted:
      return u.baseY - u.currentHeight * 0.34;
    case CandleShape.soyJar:
      return u.topY + l.h * 0.010;
    case CandleShape.candleCluster:
      return u.topY + l.h * 0.004;
  }
}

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

Paint _radialPaint(
  Offset center,
  double radius,
  List<Color> colors, {
  List<double>? stops,
}) {
  return Paint()
    ..shader = RadialGradient(
      colors: colors,
      stops: stops,
    ).createShader(Rect.fromCircle(center: center, radius: radius));
}

void _outline(
  Canvas canvas,
  Path path,
  Color color, {
  double width = 1.2,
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

void _drawTableShadow(Canvas canvas, CandleSceneLayout l, CandleTheme theme) {
  final w = l.w;
  final h = l.h;
  final cx = l.cx;
  final (double halfW, double y, double height) = switch (theme.holder) {
    CandleHolderStyle.brassCandlestick => (w * 0.24, h * 0.918, h * 0.055),
    CandleHolderStyle.slateDishWithPebbles => (w * 0.47, h * 0.943, h * 0.066),
    CandleHolderStyle.amberJarWithLid => (w * 0.39, h * 0.943, h * 0.062),
    CandleHolderStyle.porcelainSaucer => (w * 0.35, h * 0.940, h * 0.055),
    CandleHolderStyle.marbleBlock => (w * 0.31, h * 0.944, h * 0.060),
    CandleHolderStyle.silverCandelabrum => (w * 0.35, h * 0.943, h * 0.065),
  };
  final rect = Rect.fromCenter(
    center: Offset(cx + w * 0.012, y),
    width: halfW * 2.5,
    height: height * 2.0,
  );
  canvas.drawOval(
    rect,
    Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          theme.tableShadow.withValues(alpha: 0.56),
          theme.tableShadow.withValues(alpha: 0.22),
          theme.tableShadow.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const <double>[0, 0.5, 0.82, 1],
      ).createShader(rect),
  );
  final core = Rect.fromCenter(
    center: Offset(cx + w * 0.008, y),
    width: halfW * 1.8,
    height: height * 0.9,
  );
  canvas.drawOval(
    core,
    Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          theme.tableShadow.withValues(alpha: 0.45),
          Colors.transparent,
        ],
      ).createShader(core),
  );
}

// ---------------------------------------------------------------------------
// Static holders (cached in RepaintBoundaries).
// ---------------------------------------------------------------------------

class CandleBackdropPainter extends CustomPainter {
  CandleBackdropPainter({required this.theme});
  final CandleTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final l = CandleSceneLayout.resolve(theme, size.width, 1.0);
    _drawTableShadow(canvas, l, theme);
    switch (theme.holder) {
      case CandleHolderStyle.brassCandlestick:
        _drawBrassCandlestick(canvas, l, theme);
        break;
      case CandleHolderStyle.slateDishWithPebbles:
        _drawSlateDish(canvas, l, theme);
        break;
      case CandleHolderStyle.amberJarWithLid:
        _drawAmberJarAndLid(canvas, l, theme);
        break;
      case CandleHolderStyle.porcelainSaucer:
        _drawPorcelainSaucer(canvas, l, theme);
        break;
      case CandleHolderStyle.marbleBlock:
        _drawMarbleBlock(canvas, l, theme);
        break;
      case CandleHolderStyle.silverCandelabrum:
        _drawSilverCandelabrum(canvas, l, theme);
        break;
    }
  }

  void _drawBrassCandlestick(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    Paint brass(Rect rect, {bool horizontal = false}) => _linearPaint(
      rect,
      <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
      stops: const <double>[0, 0.16, 0.45, 0.8, 1],
      begin: horizontal ? Alignment.centerLeft : Alignment.topLeft,
      end: horizontal ? Alignment.centerRight : Alignment.bottomRight,
    );

    // Foot.
    final footRect = Rect.fromCenter(
      center: Offset(cx, h * 0.905),
      width: w * 0.40,
      height: h * 0.060,
    );
    canvas.drawOval(footRect, brass(footRect));
    canvas.drawOval(
      footRect.deflate(w * 0.012),
      _linearPaint(
        footRect.deflate(w * 0.012),
        <Color>[m.light, m.mid, m.dark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.902),
        width: w * 0.33,
        height: h * 0.045,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.008
        ..color = m.highlight.withValues(alpha: 0.75),
    );
    canvas.drawOval(
      footRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = m.edge.withValues(alpha: 0.7),
    );
    // Foot shadow under the bowl.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.872),
        width: w * 0.28,
        height: h * 0.018,
      ),
      Paint()..color = m.edge.withValues(alpha: 0.35),
    );

    // Turned baluster stem.
    final stem = Path()
      ..moveTo(cx - w * 0.058, h * 0.898)
      ..cubicTo(
        cx - w * 0.022,
        h * 0.872,
        cx - w * 0.026,
        h * 0.836,
        cx - w * 0.036,
        h * 0.790,
      )
      ..cubicTo(
        cx - w * 0.066,
        h * 0.768,
        cx - w * 0.070,
        h * 0.744,
        cx - w * 0.036,
        h * 0.725,
      )
      ..lineTo(cx + w * 0.036, h * 0.725)
      ..cubicTo(
        cx + w * 0.070,
        h * 0.744,
        cx + w * 0.066,
        h * 0.768,
        cx + w * 0.036,
        h * 0.790,
      )
      ..cubicTo(
        cx + w * 0.026,
        h * 0.836,
        cx + w * 0.022,
        h * 0.872,
        cx + w * 0.058,
        h * 0.898,
      )
      ..close();
    canvas.drawPath(
      stem,
      _linearPaint(
        Rect.fromLTRB(cx - w * 0.07, h * 0.72, cx + w * 0.07, h * 0.90),
        <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
        stops: const <double>[0, 0.15, 0.46, 0.8, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    _outline(canvas, stem, m.edge, width: 1.2, alpha: 0.6);

    // Knock rings/knops.
    for (final (double y, double rw, double rh) in <(double, double, double)>[
      (0.866, 0.155, 0.045),
      (0.790, 0.115, 0.036),
      (0.748, 0.135, 0.034),
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(cx, h * y),
        width: w * rw,
        height: h * rh,
      );
      canvas.drawOval(rect, brass(rect));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - w * 0.018, h * y - h * 0.004),
          width: w * rw * 0.55,
          height: h * rh * 0.32,
        ),
        Paint()..color = m.highlight.withValues(alpha: 0.55),
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = m.edge.withValues(alpha: 0.55),
      );
    }

    // Broad drip pan and socket cup.
    final panRect = Rect.fromCenter(
      center: Offset(cx, h * 0.712),
      width: w * 0.34,
      height: h * 0.050,
    );
    canvas.drawOval(panRect, brass(panRect));
    canvas.drawOval(
      panRect.deflate(w * 0.010),
      _linearPaint(
        panRect.deflate(w * 0.010),
        <Color>[m.highlight, m.light, m.mid],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      panRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = m.edge.withValues(alpha: 0.65),
    );
    final cupRect = Rect.fromLTRB(
      cx - w * 0.118,
      h * 0.664,
      cx + w * 0.118,
      h * 0.748,
    );
    final cupPath = Path()
      ..addRRect(RRect.fromRectAndRadius(cupRect, Radius.circular(w * 0.030)));
    canvas.drawPath(
      cupPath,
      _linearPaint(
        cupRect,
        <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
        stops: const <double>[0, 0.16, 0.46, 0.82, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    _outline(canvas, cupPath, m.edge, width: 1.3, alpha: 0.65);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.668),
        width: w * 0.225,
        height: h * 0.028,
      ),
      _linearPaint(
        Rect.fromCenter(
          center: Offset(cx, h * 0.668),
          width: w * 0.225,
          height: h * 0.028,
        ),
        <Color>[m.dark, m.mid, m.light],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.668),
        width: w * 0.19,
        height: h * 0.020,
      ),
      Paint()..color = m.edge.withValues(alpha: 0.55),
    );
  }

  void _drawSlateDish(Canvas canvas, CandleSceneLayout l, CandleTheme theme) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    final dishCenter = Offset(cx, h * 0.875);
    final sideRect = Rect.fromCenter(
      center: Offset(cx, h * 0.895),
      width: w * 0.90,
      height: h * 0.105,
    );
    canvas.drawOval(
      sideRect,
      _linearPaint(
        sideRect,
        <Color>[m.mid, m.dark, m.edge],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    );
    final topRect = Rect.fromCenter(
      center: dishCenter,
      width: w * 0.92,
      height: h * 0.115,
    );
    canvas.drawOval(
      topRect,
      _linearPaint(
        topRect,
        <Color>[m.highlight, m.light, m.mid, m.dark],
        stops: const <double>[0, 0.16, 0.52, 1],
      ),
    );
    // Slate mineral strata.
    canvas.save();
    final topPath = Path()..addOval(topRect);
    canvas.clipPath(topPath);
    for (var i = 0; i < 5; i++) {
      final y = dishCenter.dy + h * (-0.025 + i * 0.012);
      final strata = Path()..moveTo(topRect.left, y);
      for (var s = 1; s <= 10; s++) {
        final t = s / 10;
        strata.lineTo(
          topRect.left + topRect.width * t,
          y + math.sin(t * math.pi * 4 + i * 1.7) * h * 0.004 + i * h * 0.001,
        );
      }
      canvas.drawPath(
        strata,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 1 ? 1.6 : 1.0
          ..color = (i == 1 ? m.secondaryLight : m.highlight).withValues(
            alpha: 0.28,
          ),
      );
    }
    canvas.restore();
    canvas.drawOval(
      topRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.004
        ..color = m.highlight.withValues(alpha: 0.45),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.865),
        width: w * 0.60,
        height: h * 0.055,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = m.dark.withValues(alpha: 0.35),
    );

    // Pebbles scattered around the pillar.
    final pebbles = <(double dx, double dy, double rw, double rh, int tone)>[
      (-0.345, 0.850, 0.095, 0.056, 0),
      (0.340, 0.842, 0.088, 0.060, 1),
      (0.395, 0.884, 0.078, 0.045, 2),
      (-0.395, 0.896, 0.085, 0.042, 1),
      (-0.295, 0.908, 0.064, 0.034, 2),
      (0.275, 0.912, 0.072, 0.036, 0),
      (-0.420, 0.862, 0.050, 0.030, 2),
      (0.420, 0.804, 0.052, 0.032, 0),
    ];
    for (final p in pebbles) {
      final rect = Rect.fromCenter(
        center: Offset(cx + w * p.$1, h * p.$2),
        width: w * p.$3,
        height: h * p.$4,
      );
      final base = p.$5 == 0
          ? m.secondaryLight
          : p.$5 == 1
          ? m.secondaryMid
          : m.secondaryDark;
      canvas.drawOval(
        rect,
        _linearPaint(
          rect,
          <Color>[
            Color.lerp(base, Colors.white, 0.35)!,
            base,
            Color.lerp(base, theme.tableShadow, 0.4)!,
          ],
          stops: const <double>[0, 0.5, 1],
        ),
      );
      canvas.drawCircle(
        Offset(rect.left + rect.width * 0.32, rect.top + rect.height * 0.32),
        rect.height * 0.18,
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
    }
    // Scallop shells with radial ribs.
    for (final (double dx, double dy, double scale, bool flip)
        in <(double, double, double, bool)>[
          (-0.320, 0.870, 0.095, false),
          (0.305, 0.866, 0.082, true),
          (0.360, 0.910, 0.060, false),
        ]) {
      final c = Offset(cx + w * dx, h * dy);
      final s = w * scale;
      final shell = Path()
        ..moveTo(c.dx, c.dy + s * 0.25)
        ..cubicTo(
          c.dx - s * 0.55,
          c.dy + s * 0.05,
          c.dx - s * 0.65,
          c.dy - s * 0.40,
          c.dx - s * 0.20,
          c.dy - s * 0.50,
        )
        ..quadraticBezierTo(
          c.dx,
          c.dy - s * 0.30,
          c.dx + s * 0.20,
          c.dy - s * 0.50,
        )
        ..cubicTo(
          c.dx + s * 0.65,
          c.dy - s * 0.40,
          c.dx + s * 0.55,
          c.dy + s * 0.05,
          c.dx,
          c.dy + s * 0.25,
        )
        ..close();
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(flip ? -1 : 1, 1);
      canvas.translate(-c.dx, -c.dy);
      canvas.drawPath(
        shell,
        _linearPaint(
          Rect.fromCircle(center: c, radius: s),
          <Color>[m.secondaryHighlight, m.secondaryLight, m.secondaryMid],
          stops: const <double>[0, 0.45, 1],
        ),
      );
      for (final a in const <double>[-0.72, -0.36, 0, 0.36, 0.72]) {
        canvas.drawLine(
          Offset(c.dx, c.dy + s * 0.22),
          Offset(c.dx + s * 0.42 * a, c.dy - s * 0.44),
          Paint()
            ..strokeWidth = 1.0
            ..color = m.secondaryDark.withValues(alpha: 0.45),
        );
      }
      _outline(canvas, shell, m.secondaryDark, width: 1.0, alpha: 0.55);
      canvas.restore();
    }
  }

  void _drawAmberJarAndLid(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    final outer = _jarOuterPath(l);
    final outerRect = outer.getBounds();
    canvas.save();
    canvas.clipPath(outer);
    canvas.drawRect(
      outerRect,
      _linearPaint(
        outerRect,
        <Color>[
          m.highlight.withValues(alpha: 0.82),
          m.light.withValues(alpha: 0.72),
          m.mid.withValues(alpha: 0.86),
          m.dark.withValues(alpha: 0.94),
        ],
        stops: const <double>[0, 0.22, 0.62, 1],
      ),
    );
    final interior = _jarInteriorPath(l);
    canvas.drawPath(
      interior,
      _linearPaint(
        interior.getBounds(),
        <Color>[
          m.dark.withValues(alpha: 0.78),
          m.edge.withValues(alpha: 0.82),
          m.dark.withValues(alpha: 0.72),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    // Thick glass base.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.875),
        width: w * 0.50,
        height: h * 0.045,
      ),
      Paint()..color = m.highlight.withValues(alpha: 0.42),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.882),
        width: w * 0.45,
        height: h * 0.028,
      ),
      Paint()..color = m.edge.withValues(alpha: 0.25),
    );
    canvas.restore();
    _outline(canvas, outer, m.edge, width: 1.8, alpha: 0.72);
    // Screw-thread lip.
    final lipRect = Rect.fromLTRB(
      cx - w * 0.292,
      h * 0.452,
      cx + w * 0.292,
      h * 0.505,
    );
    final lipPath = Path()
      ..addRRect(RRect.fromRectAndRadius(lipRect, Radius.circular(h * 0.018)));
    canvas.drawPath(
      lipPath,
      _linearPaint(
        lipRect,
        <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
        stops: const <double>[0, 0.18, 0.55, 0.86, 1],
      ),
    );
    _outline(canvas, lipPath, m.edge, width: 1.4, alpha: 0.7);
    for (final frac in const <double>[0.34, 0.66]) {
      final y = lipRect.top + lipRect.height * frac;
      canvas.drawLine(
        Offset(lipRect.left + w * 0.012, y),
        Offset(lipRect.right - w * 0.012, y),
        Paint()
          ..strokeWidth = 1.0
          ..color = m.highlight.withValues(alpha: 0.40),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.454),
        width: w * 0.56,
        height: h * 0.024,
      ),
      _linearPaint(
        Rect.fromCenter(
          center: Offset(cx, h * 0.454),
          width: w * 0.56,
          height: h * 0.024,
        ),
        <Color>[m.edge, m.dark, m.mid],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );

    // Wooden lid leaning beside the jar on the right.
    final lidCenter = Offset(cx + w * 0.335, h * 0.805);
    final lidR = w * 0.105;
    final lidBack = Rect.fromCircle(
      center: Offset(lidCenter.dx + w * 0.012, lidCenter.dy + h * 0.010),
      radius: lidR,
    );
    canvas.drawCircle(
      Offset(lidCenter.dx + w * 0.010, lidCenter.dy + h * 0.010),
      lidR,
      Paint()..color = m.secondaryDark.withValues(alpha: 0.9),
    );
    canvas.drawOval(
      lidBack,
      _linearPaint(lidBack, <Color>[m.secondaryMid, m.secondaryDark, m.edge]),
    );
    final lidFace = Rect.fromCircle(center: lidCenter, radius: lidR);
    canvas.drawCircle(
      lidCenter,
      lidR,
      _linearPaint(
        lidFace,
        <Color>[
          m.secondaryHighlight,
          m.secondaryLight,
          m.secondaryMid,
          m.secondaryDark,
        ],
        stops: const <double>[0, 0.22, 0.62, 1],
      ),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(lidFace));
    for (var i = 1; i <= 4; i++) {
      final rr = lidR * (1 - i * 0.19);
      final ring = Rect.fromCircle(
        center: Offset(lidCenter.dx - lidR * 0.06, lidCenter.dy - lidR * 0.05),
        radius: rr,
      );
      canvas.drawOval(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = (i.isEven ? m.secondaryDark : m.secondaryHighlight)
              .withValues(alpha: i.isEven ? 0.4 : 0.35),
      );
    }
    canvas.restore();
    canvas.drawCircle(
      lidCenter,
      lidR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = m.secondaryDark.withValues(alpha: 0.8),
    );
    // Lid knob.
    final knobCenter = Offset(lidCenter.dx, lidCenter.dy - lidR * 0.05);
    final knobRect = Rect.fromCenter(
      center: knobCenter,
      width: lidR * 0.44,
      height: lidR * 0.30,
    );
    canvas.drawOval(
      knobRect,
      _linearPaint(knobRect, <Color>[
        m.secondaryHighlight,
        m.secondaryLight,
        m.secondaryDark,
      ]),
    );
    canvas.drawOval(
      knobRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = m.secondaryDark.withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(lidCenter.dx - lidR * 0.34, lidCenter.dy - lidR * 0.38),
      lidR * 0.06,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  void _drawPorcelainSaucer(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    final underRect = Rect.fromCenter(
      center: Offset(cx, h * 0.892),
      width: w * 0.62,
      height: h * 0.055,
    );
    canvas.drawOval(
      underRect,
      _linearPaint(
        underRect,
        <Color>[m.mid, m.dark, m.edge],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    );
    final topRect = Rect.fromCenter(
      center: Offset(cx, h * 0.876),
      width: w * 0.68,
      height: h * 0.082,
    );
    canvas.drawOval(
      topRect,
      _linearPaint(
        topRect,
        <Color>[m.highlight, m.secondaryHighlight, m.light, m.mid],
        stops: const <double>[0, 0.20, 0.60, 1],
      ),
    );
    final wellRect = Rect.fromCenter(
      center: Offset(cx, h * 0.879),
      width: w * 0.52,
      height: h * 0.058,
    );
    canvas.drawOval(
      wellRect,
      _linearPaint(
        wellRect,
        <Color>[m.mid, m.light, m.highlight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      wellRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = m.dark.withValues(alpha: 0.35),
    );
    // Embossed scalloped rim line.
    for (var i = 0; i < 16; i++) {
      final a = (i / 16) * math.pi * 2;
      final px = cx + math.cos(a) * topRect.width * 0.43;
      final py = topRect.center.dy + math.sin(a) * topRect.height * 0.39;
      canvas.drawCircle(
        Offset(px, py),
        w * 0.006,
        Paint()..color = m.dark.withValues(alpha: 0.18),
      );
    }
    canvas.drawOval(
      topRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.004
        ..color = m.secondaryMid.withValues(alpha: 0.85),
    );
    canvas.drawArc(
      topRect.deflate(w * 0.008),
      math.pi * 1.05,
      math.pi * 0.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.7),
    );
    // Soft contact shadow under the rose candle.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.842),
        width: w * 0.36,
        height: h * 0.035,
      ),
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                theme.tableShadow.withValues(alpha: 0.32),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCenter(
                center: Offset(cx, h * 0.842),
                width: w * 0.36,
                height: h * 0.035,
              ),
            ),
    );
  }

  void _drawMarbleBlock(Canvas canvas, CandleSceneLayout l, CandleTheme theme) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    final topFace = Path()
      ..moveTo(cx - w * 0.235, h * 0.770)
      ..lineTo(cx + w * 0.235, h * 0.770)
      ..lineTo(cx + w * 0.270, h * 0.815)
      ..lineTo(cx - w * 0.270, h * 0.815)
      ..close();
    final frontRect = Rect.fromLTRB(
      cx - w * 0.270,
      h * 0.815,
      cx + w * 0.270,
      h * 0.930,
    );
    final frontPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(frontRect, Radius.circular(w * 0.016)),
      );
    canvas.drawPath(
      frontPath,
      _linearPaint(
        frontRect,
        <Color>[m.mid, m.light, m.mid, m.dark],
        stops: const <double>[0, 0.25, 0.65, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawPath(
      topFace,
      _linearPaint(
        topFace.getBounds(),
        <Color>[m.highlight, m.secondaryHighlight, m.light, m.mid],
        stops: const <double>[0, 0.25, 0.65, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    // Marble veins on both faces.
    for (final (Rect bounds, Path clip, int seed) in <(Rect, Path, int)>[
      (topFace.getBounds(), topFace, 1),
      (frontRect, frontPath, 2),
    ]) {
      canvas.save();
      canvas.clipPath(clip);
      for (var i = 0; i < 4; i++) {
        final baseY = bounds.top + bounds.height * (0.18 + i * 0.20);
        final vein = Path()..moveTo(bounds.left - 2, baseY);
        for (var s = 1; s <= 8; s++) {
          final t = s / 8;
          vein.lineTo(
            bounds.left + bounds.width * t,
            baseY +
                math.sin(t * math.pi * (2.1 + i * 0.4) + i * 1.8 + seed) *
                    bounds.height *
                    0.14 +
                math.sin(t * 13 + i) * bounds.height * 0.03,
          );
        }
        canvas.drawPath(
          vein,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = i == 1 ? 1.6 : 1.0
            ..color = (i == 1 ? m.secondaryDark : m.secondaryMid).withValues(
              alpha: i == 1 ? 0.55 : 0.35,
            ),
        );
      }
      canvas.restore();
    }
    _outline(canvas, topFace, m.edge, width: 1.3, alpha: 0.5);
    _outline(canvas, frontPath, m.edge, width: 1.3, alpha: 0.5);
    canvas.drawLine(
      Offset(cx - w * 0.258, h * 0.817),
      Offset(cx + w * 0.258, h * 0.817),
      Paint()
        ..strokeWidth = 1.8
        ..color = Colors.white.withValues(alpha: 0.78),
    );
    // Small gold inlay on the block.
    canvas.drawLine(
      Offset(cx - w * 0.23, h * 0.870),
      Offset(cx + w * 0.23, h * 0.870),
      Paint()
        ..strokeWidth = 1.4
        ..color = m.secondaryMid.withValues(alpha: 0.72),
    );
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.258, h * 0.908, cx + w * 0.258, h * 0.925),
      Paint()..color = m.edge.withValues(alpha: 0.25),
    );
  }

  void _drawSilverCandelabrum(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    Paint silver(Rect rect) => _linearPaint(
      rect,
      <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
      stops: const <double>[0, 0.16, 0.46, 0.80, 1],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    // Ornate layered base.
    final baseLower = Rect.fromCenter(
      center: Offset(cx, h * 0.912),
      width: w * 0.64,
      height: h * 0.060,
    );
    canvas.drawOval(baseLower, silver(baseLower));
    canvas.drawOval(
      baseLower,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = m.edge.withValues(alpha: 0.65),
    );
    final baseUpper = Rect.fromCenter(
      center: Offset(cx, h * 0.890),
      width: w * 0.50,
      height: h * 0.055,
    );
    canvas.drawOval(baseUpper, silver(baseUpper));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.886),
        width: w * 0.42,
        height: h * 0.036,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = m.highlight.withValues(alpha: 0.7),
    );
    // Beading along the base.
    for (var i = -5; i <= 5; i++) {
      final bx = cx + i * w * 0.045;
      final by = h * 0.905 + i.abs() * h * 0.0015;
      canvas.drawCircle(
        Offset(bx, by),
        w * 0.010,
        Paint()..color = m.highlight.withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        Offset(bx, by),
        w * 0.010,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = m.edge.withValues(alpha: 0.45),
      );
    }

    // Central baluster stem.
    final stem = Path()
      ..moveTo(cx - w * 0.045, h * 0.890)
      ..cubicTo(
        cx - w * 0.025,
        h * 0.850,
        cx - w * 0.030,
        h * 0.800,
        cx - w * 0.038,
        h * 0.740,
      )
      ..cubicTo(
        cx - w * 0.065,
        h * 0.710,
        cx - w * 0.060,
        h * 0.665,
        cx - w * 0.030,
        h * 0.630,
      )
      ..lineTo(cx + w * 0.030, h * 0.630)
      ..cubicTo(
        cx + w * 0.060,
        h * 0.665,
        cx + w * 0.065,
        h * 0.710,
        cx + w * 0.038,
        h * 0.740,
      )
      ..cubicTo(
        cx + w * 0.030,
        h * 0.800,
        cx + w * 0.025,
        h * 0.850,
        cx + w * 0.045,
        h * 0.890,
      )
      ..close();
    canvas.drawPath(
      stem,
      _linearPaint(
        Rect.fromLTRB(cx - w * 0.065, h * 0.63, cx + w * 0.065, h * 0.89),
        <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
        stops: const <double>[0, 0.14, 0.46, 0.82, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    _outline(canvas, stem, m.edge, width: 1.2, alpha: 0.55);
    for (final (double y, double rw, double rh) in <(double, double, double)>[
      (0.842, 0.150, 0.040),
      (0.745, 0.130, 0.036),
      (0.668, 0.170, 0.042),
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(cx, h * y),
        width: w * rw,
        height: h * rh,
      );
      canvas.drawOval(rect, silver(rect));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - w * 0.014, h * y - h * 0.004),
          width: w * rw * 0.5,
          height: h * rh * 0.3,
        ),
        Paint()..color = m.highlight.withValues(alpha: 0.65),
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = m.edge.withValues(alpha: 0.55),
      );
    }

    // Curved arms reaching the three cups.
    final leftCup = l.units[0];
    final centerCup = l.units[1];
    final rightCup = l.units[2];
    for (final isLeft in <bool>[true, false]) {
      final cup = isLeft ? leftCup : rightCup;
      final start = Offset(cx, h * (isLeft ? 0.785 : 0.810));
      final end = Offset(cup.baseCenter.dx, cup.baseY + h * 0.035);
      final dir = isLeft ? -1.0 : 1.0;
      final arm = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          cx + dir * w * 0.12,
          start.dy + h * 0.055,
          cup.baseCenter.dx - dir * w * 0.06,
          cup.baseY + h * 0.085,
          end.dx,
          end.dy,
        );
      canvas.drawPath(
        arm,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.042
          ..color = m.edge.withValues(alpha: 0.55),
      );
      canvas.drawPath(
        arm,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.032
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[m.highlight, m.light, m.mid, m.dark, m.mid],
            stops: const <double>[0, 0.16, 0.46, 0.8, 1],
          ).createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      canvas.drawPath(
        arm,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.009
          ..color = Colors.white.withValues(alpha: 0.55),
      );
      // Scroll curl under each arm.
      final curlCenter = Offset(
        cx + dir * w * (isLeft ? 0.20 : 0.215),
        h * (isLeft ? 0.800 : 0.830),
      );
      final curlPath = Path();
      for (var i = 0; i <= 20; i++) {
        final t = i / 20;
        final a = t * math.pi * 2.2 * dir;
        final r = w * (0.055 - 0.035 * t);
        final p = Offset(
          curlCenter.dx + math.cos(a) * r,
          curlCenter.dy + math.sin(a) * r * 0.8,
        );
        if (i == 0) {
          curlPath.moveTo(p.dx, p.dy);
        } else {
          curlPath.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        curlPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.016
          ..color = m.mid,
      );
      canvas.drawPath(
        curlPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.006
          ..color = m.highlight.withValues(alpha: 0.65),
      );
    }

    // Three flared silver cups.
    for (final unit in <CandleUnitLayout>[leftCup, centerCup, rightCup]) {
      final rimW = unit.bodyWidth * 1.62;
      final cupPath = Path()
        ..moveTo(unit.baseCenter.dx - rimW / 2, unit.baseY - h * 0.004)
        ..cubicTo(
          unit.baseCenter.dx - rimW * 0.42,
          unit.baseY + h * 0.030,
          unit.baseCenter.dx - rimW * 0.25,
          unit.baseY + h * 0.050,
          unit.baseCenter.dx,
          unit.baseY + h * 0.052,
        )
        ..cubicTo(
          unit.baseCenter.dx + rimW * 0.25,
          unit.baseY + h * 0.050,
          unit.baseCenter.dx + rimW * 0.42,
          unit.baseY + h * 0.030,
          unit.baseCenter.dx + rimW / 2,
          unit.baseY - h * 0.004,
        )
        ..close();
      final cupBounds = cupPath.getBounds();
      canvas.drawPath(cupPath, silver(cupBounds));
      _outline(canvas, cupPath, m.edge, width: 1.2, alpha: 0.65);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(unit.baseCenter.dx, unit.baseY - h * 0.004),
          width: rimW,
          height: h * 0.030,
        ),
        _linearPaint(
          Rect.fromCenter(
            center: Offset(unit.baseCenter.dx, unit.baseY - h * 0.004),
            width: rimW,
            height: h * 0.030,
          ),
          <Color>[m.dark, m.mid, m.light],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(unit.baseCenter.dx, unit.baseY - h * 0.004),
          width: rimW * 0.86,
          height: h * 0.022,
        ),
        Paint()..color = m.edge.withValues(alpha: 0.65),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CandleBackdropPainter oldDelegate) {
    return oldDelegate.theme != theme;
  }
}

/// Static foreground holder details and glass overlays.
class CandleFrontPainter extends CustomPainter {
  CandleFrontPainter({required this.theme});
  final CandleTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final l = CandleSceneLayout.resolve(theme, size.width, 1.0);
    switch (theme.holder) {
      case CandleHolderStyle.brassCandlestick:
        _drawCandlestickLip(canvas, l, theme);
        break;
      case CandleHolderStyle.amberJarWithLid:
        _drawJarGlassFront(canvas, l, theme);
        break;
      case CandleHolderStyle.silverCandelabrum:
        _drawCandelabrumCupRims(canvas, l, theme);
        break;
      case CandleHolderStyle.slateDishWithPebbles:
      case CandleHolderStyle.porcelainSaucer:
      case CandleHolderStyle.marbleBlock:
        break;
    }
  }

  void _drawCandlestickLip(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final unit = l.units.first;
    final m = theme.holderPalette;
    final rect = Rect.fromCenter(
      center: Offset(unit.baseCenter.dx, unit.baseY - l.h * 0.005),
      width: unit.bodyWidth * 1.16,
      height: l.h * 0.030,
    );
    final lip = Path()
      ..addArc(rect, 0, math.pi)
      ..close();
    canvas.drawPath(
      lip,
      _linearPaint(
        rect,
        <Color>[m.highlight, m.light, m.mid, m.dark],
        stops: const <double>[0, 0.25, 0.62, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    _outline(canvas, lip, m.edge, width: 1.1, alpha: 0.65);
    canvas.drawArc(
      rect.deflate(2),
      math.pi * 0.10,
      math.pi * 0.80,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = m.highlight.withValues(alpha: 0.6),
    );
  }

  void _drawJarGlassFront(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final w = l.w;
    final h = l.h;
    final cx = l.cx;
    final m = theme.holderPalette;
    final outer = _jarOuterPath(l);
    final bounds = outer.getBounds();
    canvas.save();
    canvas.clipPath(outer);
    // Warm amber glass tint in front of the wax.
    canvas.drawRect(
      bounds,
      _linearPaint(
        bounds,
        <Color>[
          m.highlight.withValues(alpha: 0.14),
          m.light.withValues(alpha: 0.08),
          m.mid.withValues(alpha: 0.12),
          m.dark.withValues(alpha: 0.18),
        ],
        stops: const <double>[0, 0.25, 0.65, 1],
      ),
    );
    // Curved glass reflections on both sides.
    final leftReflection = Path()
      ..moveTo(cx - w * 0.235, h * 0.505)
      ..cubicTo(
        cx - w * 0.225,
        h * 0.64,
        cx - w * 0.225,
        h * 0.76,
        cx - w * 0.205,
        h * 0.868,
      );
    final rightReflection = Path()
      ..moveTo(cx + w * 0.235, h * 0.505)
      ..cubicTo(
        cx + w * 0.225,
        h * 0.64,
        cx + w * 0.225,
        h * 0.76,
        cx + w * 0.205,
        h * 0.868,
      );
    canvas.drawPath(
      leftReflection,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.030
        ..color = m.highlight.withValues(alpha: 0.24),
    );
    canvas.drawPath(
      leftReflection,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.009
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      rightReflection,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.015
        ..color = m.light.withValues(alpha: 0.18),
    );
    final highlightRect = Rect.fromCenter(
      center: Offset(cx - w * 0.145, h * 0.555),
      width: w * 0.036,
      height: h * 0.020,
    );
    canvas.drawOval(
      highlightRect,
      Paint()..color = Colors.white.withValues(alpha: 0.48),
    );
    canvas.restore();
    // Glass edge & lip highlights.
    _outline(canvas, outer, m.edge, width: 1.7, alpha: 0.65);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.456),
        width: w * 0.565,
        height: h * 0.026,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = m.highlight.withValues(alpha: 0.72),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, h * 0.456), radius: w * 0.275),
      math.pi * 1.08,
      math.pi * 0.32,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  void _drawCandelabrumCupRims(
    Canvas canvas,
    CandleSceneLayout l,
    CandleTheme theme,
  ) {
    final m = theme.holderPalette;
    for (final unit in l.units) {
      final rect = Rect.fromCenter(
        center: Offset(unit.baseCenter.dx, unit.baseY - l.h * 0.005),
        width: unit.bodyWidth * 1.52,
        height: l.h * 0.028,
      );
      final rim = Path()
        ..addArc(rect, 0, math.pi)
        ..close();
      canvas.drawPath(
        rim,
        _linearPaint(
          rect,
          <Color>[m.highlight, m.light, m.mid, m.dark],
          stops: const <double>[0, 0.25, 0.62, 1],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      );
      _outline(canvas, rim, m.edge, width: 1.0, alpha: 0.65);
      canvas.drawArc(
        rect.deflate(2),
        math.pi * 0.12,
        math.pi * 0.76,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CandleFrontPainter oldDelegate) {
    return oldDelegate.theme != theme;
  }
}

// ---------------------------------------------------------------------------
// Dynamic candle layer: wax, drips, wick, flame, glow and smoke.
// ---------------------------------------------------------------------------

class CandleDynamicPainter extends CustomPainter {
  CandleDynamicPainter({
    required this.theme,
    required this.progress,
    required this.flameVisual,
    required this.flickerT,
    required this.sway,
    required this.flameScale,
    required this.glowBoost,
    required this.extinguish,
    required this.litAmount,
    required this.smokeT,
    required this.isRunning,
    required this.isPaused,
  });

  final CandleTheme theme;
  final double progress;
  final CandleFlameVisual flameVisual;
  final double flickerT;
  final double sway;
  final double flameScale;
  final double glowBoost;
  final double extinguish;
  final double litAmount;
  final double smokeT;
  final bool isRunning;
  final bool isPaused;

  @override
  void paint(Canvas canvas, Size size) {
    final l = CandleSceneLayout.resolve(theme, size.width, progress);
    final burn = (1 - l.progress).clamp(0.0, 1.0);
    final flameIntensity = _flameIntensity;

    _drawAtmosphere(canvas, l, flameIntensity);
    for (final unit in l.units) {
      _drawCandleBody(canvas, l, unit, burn, flameIntensity);
    }
    for (final unit in l.units) {
      _drawWick(canvas, l, unit, burn);
      _drawFlame(canvas, l, unit, flameIntensity);
    }
    _drawSmoke(canvas, l);
  }

  double get _flameIntensity {
    if (flameVisual == CandleFlameVisual.off) return 0;
    final lit = litAmount.clamp(0.0, 1.0);
    final ext = (1 - extinguish.clamp(0.0, 1.0));
    return (lit * ext * (0.62 + glowBoost)).clamp(0.0, 1.4);
  }

  double _unitIrregular(CandleUnitLayout unit) {
    final phase = flickerT * math.pi * 2 + unit.phase;
    return math.sin(phase) * 0.55 +
        math.sin(phase * 2.1 + 1.3) * 0.25 +
        math.sin(phase * 3.7 + 0.7) * 0.12 +
        math.sin(phase * 5.3 + 0.4) * 0.08;
  }

  void _drawAtmosphere(Canvas canvas, CandleSceneLayout l, double intensity) {
    if (intensity <= 0.01) return;
    final w = l.w;
    final h = l.h;
    for (final unit in l.units) {
      final irregular = flameVisual == CandleFlameVisual.flicker
          ? _unitIrregular(unit)
          : 0.0;
      final glowCenter = Offset(
        unit.wickTop.dx + irregular * w * 0.008,
        unit.wickTop.dy - unit.flameHeight * 0.45,
      );
      final radius = math.max(w * 0.36, unit.bodyWidth * 1.65);
      final alpha = (intensity * (0.26 + glowBoost * 0.6)).clamp(0.0, 0.55);
      canvas.drawCircle(
        glowCenter,
        radius,
        _radialPaint(
          glowCenter,
          radius,
          <Color>[
            theme.backgroundGlow.withValues(alpha: alpha),
            theme.glow.withValues(alpha: alpha * 0.46),
            Colors.transparent,
          ],
          stops: const <double>[0, 0.45, 1],
        ),
      );
      // Narrower warm pool of light cast onto nearby holder surfaces.
      final castCenter = Offset(
        unit.baseCenter.dx,
        unit.wickBase.dy + l.h * 0.02,
      );
      final castRect = Rect.fromCenter(
        center: castCenter,
        width: math.max(w * 0.45, unit.bodyWidth * 2.3),
        height: h * 0.16,
      );
      canvas.drawOval(
        castRect,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              theme.glow.withValues(alpha: alpha * 0.42),
              Colors.transparent,
            ],
          ).createShader(castRect),
      );
    }
  }

  void _drawCandleBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    if (unit.currentHeight <= 0.5) {
      _drawMeltedPuddle(canvas, l, unit);
      return;
    }
    switch (theme.shape) {
      case CandleShape.tallTaper:
      case CandleShape.candleCluster:
        _drawTaperBody(canvas, l, unit, burn, flameIntensity);
        break;
      case CandleShape.widePillarWavy:
        _drawWavyPillarBody(canvas, l, unit, burn, flameIntensity);
        break;
      case CandleShape.soyJar:
        _drawJarWaxBody(canvas, l, unit, burn, flameIntensity);
        break;
      case CandleShape.roseSculpted:
        _drawRoseBody(canvas, l, unit, burn, flameIntensity);
        break;
      case CandleShape.hexColumn:
        _drawHexBody(canvas, l, unit, burn, flameIntensity);
        break;
    }
  }

  void _drawMeltedPuddle(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
  ) {
    final width =
        unit.bodyWidth * (theme.shape == CandleShape.soyJar ? 0.92 : 0.82);
    final center = Offset(
      unit.baseCenter.dx,
      unit.baseY -
          (theme.holder == CandleHolderStyle.slateDishWithPebbles
              ? l.h * 0.004
              : 0),
    );
    final rect = Rect.fromCenter(
      center: center,
      width: width,
      height: l.h * 0.022,
    );
    canvas.drawOval(
      rect,
      _linearPaint(rect, <Color>[
        theme.waxHighlight,
        theme.pool,
        theme.waxShadow,
      ]),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          center.dx - width * 0.15,
          center.dy - rect.height * 0.12,
        ),
        width: width * 0.35,
        height: rect.height * 0.35,
      ),
      Paint()..color = theme.waxHighlight.withValues(alpha: 0.45),
    );
  }

  Path _drawWaxBase(
    Canvas canvas,
    Path bodyPath,
    Rect bounds,
    double flameIntensity,
  ) {
    canvas.drawPath(
      bodyPath,
      _linearPaint(
        bounds,
        <Color>[
          theme.waxHighlight,
          theme.waxTop,
          theme.waxMid,
          theme.waxShadow,
        ],
        stops: const <double>[0, 0.20, 0.56, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.save();
    canvas.clipPath(bodyPath);
    _drawWaxTexture(canvas, bounds, false);
    if (flameIntensity > 0.01) {
      final cx = bounds.center.dx;
      final glowCenter = Offset(cx, bounds.top + bounds.height * 0.12);
      final radius = math.max(bounds.width, bounds.height) * 0.85;
      canvas.drawCircle(
        glowCenter,
        radius,
        _radialPaint(
          glowCenter,
          radius,
          <Color>[
            theme.glow.withValues(alpha: 0.38 * flameIntensity),
            theme.glow.withValues(alpha: 0.10 * flameIntensity),
            Colors.transparent,
          ],
          stops: const <double>[0, 0.45, 1],
        ),
      );
    }
    // Soft edge shading around the body.
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, bounds.width * 0.045)
        ..color = theme.waxShadow.withValues(alpha: 0.22),
    );
    canvas.restore();
    _outline(canvas, bodyPath, theme.waxShadow, width: 1.2, alpha: 0.55);
    return bodyPath;
  }

  void _drawWaxTexture(Canvas canvas, Rect bounds, bool vertical) {
    final strength = theme.waxTextureStrength;
    final rng = math.Random(theme.style.index * 991 + 17);
    switch (theme.waxTexture) {
      case CandleWaxTexture.smoothIvory:
        for (final dx in const <double>[-0.30, -0.10, 0.14, 0.32]) {
          canvas.drawLine(
            Offset(bounds.left + bounds.width * (0.5 + dx), bounds.top + 2),
            Offset(
              bounds.left + bounds.width * (0.5 + dx * 0.8),
              bounds.bottom - 2,
            ),
            Paint()
              ..strokeWidth = 1.2
              ..color = (dx < 0 ? theme.waxHighlight : theme.waxShadow)
                  .withValues(alpha: 0.20 * strength),
          );
        }
        break;
      case CandleWaxTexture.coolPillar:
        for (var i = 0; i < 5; i++) {
          final y = bounds.top + bounds.height * (0.12 + i * 0.19);
          canvas.drawLine(
            Offset(bounds.left + 4, y),
            Offset(bounds.right - 4, y + math.sin(i * 1.3) * 2),
            Paint()
              ..strokeWidth = 1.1
              ..color = (i.isEven ? theme.waxHighlight : theme.waxShadow)
                  .withValues(alpha: 0.24 * strength),
          );
        }
        for (var i = 0; i < 10; i++) {
          final x = bounds.left + rng.nextDouble() * bounds.width;
          final y = bounds.top + 3 + rng.nextDouble() * (bounds.height - 6);
          canvas.drawCircle(
            Offset(x, y),
            math.max(0.5, bounds.width * 0.008),
            Paint()
              ..color = theme.waxHighlight.withValues(alpha: 0.28 * strength),
          );
        }
        break;
      case CandleWaxTexture.soySpeckled:
        for (var i = 0; i < 26; i++) {
          final x = bounds.left + rng.nextDouble() * bounds.width;
          final y = bounds.top + 3 + rng.nextDouble() * (bounds.height - 6);
          final dark = i.isEven;
          canvas.drawCircle(
            Offset(x, y),
            math.max(0.6, bounds.width * (0.006 + rng.nextDouble() * 0.006)),
            Paint()
              ..color = (dark ? theme.waxShadow : theme.waxHighlight)
                  .withValues(alpha: (dark ? 0.38 : 0.34) * strength),
          );
        }
        break;
      case CandleWaxTexture.layeredPetal:
        for (var i = 0; i < 5; i++) {
          final x = bounds.left + bounds.width * (0.2 + i * 0.15);
          canvas.drawLine(
            Offset(x, bounds.top + 2),
            Offset(x - bounds.width * 0.10, bounds.bottom - 2),
            Paint()
              ..strokeWidth = 1.0
              ..color = theme.waxHighlight.withValues(alpha: 0.18 * strength),
          );
        }
        break;
      case CandleWaxTexture.matteHex:
        for (var i = 0; i < 12; i++) {
          final x = bounds.left + rng.nextDouble() * bounds.width;
          final y = bounds.top + rng.nextDouble() * bounds.height;
          final len = bounds.height * (0.03 + rng.nextDouble() * 0.05);
          canvas.drawLine(
            Offset(x, y),
            Offset(x + len * 0.25, y + len),
            Paint()
              ..strokeWidth = 0.7
              ..color = (i.isEven ? theme.waxHighlight : Colors.black)
                  .withValues(alpha: 0.10 * strength),
          );
        }
        break;
      case CandleWaxTexture.glossyPurple:
        canvas.drawRect(
          Rect.fromLTWH(
            bounds.left + bounds.width * 0.14,
            bounds.top,
            bounds.width * 0.18,
            bounds.height,
          ),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                theme.waxHighlight.withValues(alpha: 0.34 * strength),
                theme.waxHighlight.withValues(alpha: 0.10 * strength),
                Colors.transparent,
              ],
            ).createShader(bounds),
        );
        for (final dx in const <double>[0.42, 0.68]) {
          canvas.drawLine(
            Offset(bounds.left + bounds.width * dx, bounds.top + 2),
            Offset(bounds.left + bounds.width * dx, bounds.bottom - 2),
            Paint()
              ..strokeWidth = 1.0
              ..color = theme.waxShadow.withValues(alpha: 0.20 * strength),
          );
        }
        break;
    }
  }

  void _drawWaxPool(
    Canvas canvas,
    Offset center,
    double radiusX,
    double radiusY,
    double depth,
  ) {
    final d = depth.clamp(0.0, 1.0);
    final rimRect = Rect.fromCenter(
      center: center,
      width: radiusX * 2,
      height: radiusY * 2,
    );
    canvas.drawOval(
      rimRect,
      _linearPaint(
        rimRect,
        <Color>[theme.waxHighlight, theme.pool, theme.waxShadow],
        stops: const <double>[0, 0.5, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      rimRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = theme.waxShadow.withValues(alpha: 0.35),
    );
    final innerRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radiusY * 0.12),
      width: radiusX * (0.98 + 0.55 * d),
      height: radiusY * (0.65 + 0.45 * d),
    );
    canvas.drawOval(
      innerRect,
      _linearPaint(
        innerRect,
        <Color>[
          Color.lerp(theme.pool, theme.waxHighlight, 0.28)!,
          theme.pool,
          theme.waxShadow,
        ],
        stops: const <double>[0, 0.55, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    // Deeper inner depression grows as the candle melts.
    if (d > 0.08) {
      final deepRect = Rect.fromCenter(
        center: Offset(center.dx, center.dy + radiusY * 0.18),
        width: radiusX * (0.45 + 0.45 * d),
        height: radiusY * (0.30 + 0.42 * d),
      );
      canvas.drawOval(
        deepRect,
        Paint()..color = theme.waxShadow.withValues(alpha: 0.24 + 0.32 * d),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            center.dx - radiusX * 0.20,
            center.dy - radiusY * 0.10,
          ),
          width: radiusX * 0.38,
          height: radiusY * 0.26,
        ),
        Paint()..color = theme.waxHighlight.withValues(alpha: 0.42 + 0.15 * d),
      );
    }
  }

  void _drawTaperBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    final path = _taperBodyPath(unit, l);
    final bounds = path.getBounds();
    _drawWaxBase(canvas, path, bounds, flameIntensity);
    _drawDrips(canvas, l, unit);

    final topWidth = unit.bodyWidth * (1 - 0.22 * l.progress);
    final rimRect = Rect.fromCenter(
      center: Offset(unit.baseCenter.dx, unit.topY),
      width: topWidth,
      height: l.h * 0.022,
    );
    canvas.drawOval(
      rimRect,
      _linearPaint(
        rimRect,
        <Color>[theme.waxHighlight, theme.waxTop, theme.waxShadow],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawOval(
      rimRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = theme.waxShadow.withValues(alpha: 0.45),
    );
    final melted = (1 - l.progress).clamp(0.0, 1.0);
    _drawWaxPool(
      canvas,
      Offset(unit.baseCenter.dx, unit.topY + l.h * 0.002),
      topWidth * 0.38,
      l.h * 0.0105,
      0.18 + melted * 0.82,
    );
  }

  void _drawWavyPillarBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    final path = _wavyPillarBodyPath(unit, l);
    final bounds = path.getBounds();
    _drawWaxBase(canvas, path, bounds, flameIntensity);
    _drawDrips(canvas, l, unit);

    // Wavy rim highlight along the top edge.
    final rim = Path();
    for (var i = 0; i <= 24; i++) {
      final x = unit.left + unit.bodyWidth * (i / 24);
      final y = _wavyRimAt(unit, l, x);
      if (i == 0) {
        rim.moveTo(x, y);
      } else {
        rim.lineTo(x, y);
      }
    }
    canvas.drawPath(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2
        ..color = theme.waxHighlight.withValues(alpha: 0.82),
    );
    canvas.drawPath(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.0
        ..color = theme.waxShadow.withValues(alpha: 0.35),
    );
    final melted = (1 - l.progress).clamp(0.0, 1.0);
    _drawWaxPool(
      canvas,
      Offset(unit.baseCenter.dx, unit.topY + l.h * 0.004),
      unit.bodyWidth * 0.33,
      l.h * 0.022,
      0.15 + melted * 0.85,
    );
    // Soft cool bands across the pillar for the wax texture.
    for (var i = 0; i < 3; i++) {
      final y = unit.topY + unit.currentHeight * (0.25 + i * 0.22);
      canvas.drawLine(
        Offset(unit.left + 4, y),
        Offset(unit.right - 4, y),
        Paint()
          ..strokeWidth = 1.2
          ..color = (i.isEven ? theme.waxHighlight : theme.waxMid).withValues(
            alpha: 0.18,
          ),
      );
    }
  }

  void _drawJarWaxBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    final interior = _jarInteriorPath(l);
    canvas.save();
    canvas.clipPath(interior);
    final bodyRect = Rect.fromLTRB(
      unit.baseCenter.dx - unit.bodyWidth / 2,
      unit.topY,
      unit.baseCenter.dx + unit.bodyWidth / 2,
      unit.baseY,
    );
    final bodyPath = Path.from(interior);
    // Fill the entire interior below the wax line with soy wax.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        interior.getBounds().left,
        unit.topY,
        interior.getBounds().right,
        unit.baseY + 10,
      ),
    );
    canvas.drawPath(
      bodyPath,
      _linearPaint(
        interior.getBounds(),
        <Color>[
          theme.waxHighlight,
          theme.waxTop,
          theme.waxMid,
          theme.waxShadow,
        ],
        stops: const <double>[0, 0.20, 0.58, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    _drawWaxTexture(canvas, bodyRect, false);
    if (flameIntensity > 0.01) {
      final glowCenter = Offset(unit.baseCenter.dx, unit.topY + l.h * 0.03);
      final radius = unit.bodyWidth * 0.9;
      canvas.drawCircle(
        glowCenter,
        radius,
        _radialPaint(glowCenter, radius, <Color>[
          theme.glow.withValues(alpha: 0.42 * flameIntensity),
          Colors.transparent,
        ]),
      );
    }
    // Edge shading against the glass wall.
    canvas.drawPath(
      interior,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = l.w * 0.028
        ..color = theme.waxShadow.withValues(alpha: 0.30),
    );
    canvas.restore();

    // Top soy wax surface.
    final surfaceRect = Rect.fromCenter(
      center: Offset(unit.baseCenter.dx, unit.topY),
      width: unit.bodyWidth,
      height: l.h * 0.040,
    );
    canvas.drawOval(
      surfaceRect,
      _linearPaint(
        surfaceRect,
        <Color>[theme.waxHighlight, theme.waxTop, theme.waxMid],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    final melted = (1 - l.progress).clamp(0.0, 1.0);
    _drawWaxPool(
      canvas,
      Offset(unit.baseCenter.dx, unit.topY + l.h * 0.001),
      unit.bodyWidth * 0.34,
      l.h * 0.014,
      0.18 + melted * 0.82,
    );
    _drawDrips(canvas, l, unit);
    canvas.restore();
  }

  void _drawRoseBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    final cx = unit.baseCenter.dx;
    final scale = unit.currentHeight / unit.fullHeight;
    final centerY = unit.baseY - unit.fullHeight * 0.52 * scale;
    final center = Offset(cx, centerY);
    final widthScale = 0.32 + 0.68 * l.progress;
    final rx = unit.bodyWidth * 0.5 * widthScale;
    final ry = unit.fullHeight * 0.52 * scale;
    final melted = (1 - l.progress).clamp(0.0, 1.0);

    // Petal layers from outer to inner.
    final layers = <(double radius, int count, double rot, double shade)>[
      (1.00, 6, 0.25, 0.00),
      (0.78, 5, 0.72, 0.18),
      (0.56, 5, 0.15, 0.36),
      (0.36, 4, 0.85, 0.55),
    ];
    for (final layer in layers) {
      for (var j = 0; j < layer.$2; j++) {
        final angle = (j / layer.$2) * math.pi * 2 + layer.$3;
        final petalLenX = rx * layer.$1;
        final petalLenY = ry * layer.$1;
        final petal = Path()
          ..moveTo(0, -petalLenY * 0.42)
          ..cubicTo(
            petalLenX * 0.42,
            -petalLenY * 0.72,
            petalLenX * 0.95,
            -petalLenY * 0.40,
            petalLenX,
            0,
          )
          ..cubicTo(
            petalLenX * 0.95,
            petalLenY * 0.40,
            petalLenX * 0.42,
            petalLenY * 0.72,
            0,
            petalLenY * 0.42,
          )
          ..cubicTo(
            -petalLenX * 0.12,
            petalLenY * 0.22,
            -petalLenX * 0.12,
            -petalLenY * 0.22,
            0,
            -petalLenY * 0.42,
          )
          ..close();
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        final bounds = Rect.fromCircle(center: Offset.zero, radius: petalLenX);
        final baseTop = Color.lerp(
          theme.waxMid,
          theme.waxHighlight,
          0.30 + layer.$4 * 0.50,
        )!;
        final baseMid = Color.lerp(theme.waxMid, theme.waxTop, layer.$4)!;
        final baseShadow = Color.lerp(
          theme.waxShadow,
          theme.waxMid,
          layer.$4 * 0.7,
        )!;
        canvas.drawPath(
          petal,
          _linearPaint(
            bounds,
            <Color>[
              Color.lerp(baseTop, theme.waxHighlight, 0.35)!,
              baseTop,
              baseMid,
              baseShadow,
            ],
            stops: const <double>[0, 0.28, 0.68, 1],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
        // Warm glow near the flower center.
        if (flameIntensity > 0.01) {
          final glowCenter = Offset(-petalLenX * 0.4, -petalLenY * 0.35);
          canvas.drawCircle(
            glowCenter,
            petalLenX * 0.7,
            _radialPaint(glowCenter, petalLenX * 0.7, <Color>[
              theme.glow.withValues(alpha: 0.20 * flameIntensity),
              Colors.transparent,
            ]),
          );
        }
        // Petal ridge & edge highlight.
        final ridge = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(
            petalLenX * 0.45,
            -petalLenY * 0.08,
            petalLenX * 0.88,
            0,
          );
        canvas.drawPath(
          ridge,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = theme.waxShadow.withValues(alpha: 0.22),
        );
        canvas.drawPath(
          petal,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = theme.waxShadow.withValues(alpha: 0.42),
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(petalLenX * 0.40, -petalLenY * 0.15),
            width: petalLenX * 0.65,
            height: petalLenY * 0.40,
          ),
          math.pi * 1.05,
          math.pi * 0.65,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = theme.waxHighlight.withValues(alpha: 0.55),
        );
        canvas.restore();
      }
    }
    // Center rose bud spiral.
    final budCenter = Offset(center.dx, center.dy - ry * 0.05);
    for (var i = 0; i < 3; i++) {
      final r = rx * (0.20 - i * 0.045);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(budCenter.dx, budCenter.dy),
          width: r * 2,
          height: r * 1.5,
        ),
        i * 1.3 + 0.2,
        math.pi * 1.35,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1.4, rx * 0.06)
          ..color = (i.isEven ? theme.waxHighlight : theme.waxShadow)
              .withValues(alpha: 0.55),
      );
    }
    // Center wax pool around the wick.
    _drawWaxPool(
      canvas,
      Offset(unit.wickBase.dx, unit.wickBase.dy + l.h * 0.002),
      rx * 0.24,
      ry * 0.20,
      0.15 + melted * 0.85,
    );
    // Wax glaze drips down outer petals onto the saucer.
    _drawDrips(canvas, l, unit);
  }

  void _drawHexBody(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
    double flameIntensity,
  ) {
    final cx = unit.baseCenter.dx;
    final half = unit.bodyWidth / 2;
    final depth = unit.bodyWidth * 0.28;
    final cy = unit.topY;
    final silhouette = _hexSilhouette(unit, l);
    final bounds = silhouette.getBounds();
    // Base silhouette fill.
    canvas.drawPath(
      silhouette,
      _linearPaint(
        bounds,
        <Color>[theme.waxHighlight, theme.waxMid, theme.waxShadow],
        stops: const <double>[0, 0.35, 1],
      ),
    );
    // Three visible prism facets.
    final leftFacet = Path()
      ..moveTo(cx - half, cy)
      ..lineTo(cx - half * 0.5, cy + depth * 0.5)
      ..lineTo(cx - half * 0.5, unit.baseY)
      ..lineTo(cx - half, unit.baseY)
      ..close();
    final frontFacet = Path()
      ..moveTo(cx - half * 0.5, cy + depth * 0.5)
      ..lineTo(cx + half * 0.5, cy + depth * 0.5)
      ..lineTo(cx + half * 0.5, unit.baseY)
      ..lineTo(cx - half * 0.5, unit.baseY)
      ..close();
    final rightFacet = Path()
      ..moveTo(cx + half, cy)
      ..lineTo(cx + half * 0.5, cy + depth * 0.5)
      ..lineTo(cx + half * 0.5, unit.baseY)
      ..lineTo(cx + half, unit.baseY)
      ..close();
    canvas.drawPath(
      leftFacet,
      _linearPaint(
        leftFacet.getBounds(),
        <Color>[theme.waxHighlight, theme.waxTop, theme.waxMid],
        stops: const <double>[0, 0.5, 1],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
    canvas.drawPath(
      frontFacet,
      _linearPaint(
        frontFacet.getBounds(),
        <Color>[theme.waxTop, theme.waxMid, theme.waxShadow],
        stops: const <double>[0, 0.55, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    canvas.drawPath(
      rightFacet,
      _linearPaint(
        rightFacet.getBounds(),
        <Color>[theme.waxMid, theme.waxShadow, theme.waxShadow],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    // Matte texture clipped to silhouette.
    canvas.save();
    canvas.clipPath(silhouette);
    _drawWaxTexture(canvas, bounds, true);
    if (flameIntensity > 0.01) {
      final glowCenter = Offset(cx, cy);
      final radius = unit.bodyWidth * 1.15;
      canvas.drawCircle(
        glowCenter,
        radius,
        _radialPaint(glowCenter, radius, <Color>[
          theme.glow.withValues(alpha: 0.26 * flameIntensity),
          Colors.transparent,
        ]),
      );
    }
    canvas.restore();

    // Gold rim on top follows the melting height.
    final hex = Path()
      ..moveTo(cx - half, cy)
      ..lineTo(cx - half * 0.5, cy - depth * 0.5)
      ..lineTo(cx + half * 0.5, cy - depth * 0.5)
      ..lineTo(cx + half, cy)
      ..lineTo(cx + half * 0.5, cy + depth * 0.5)
      ..lineTo(cx - half * 0.5, cy + depth * 0.5)
      ..close();
    canvas.drawPath(
      hex,
      _linearPaint(
        hex.getBounds(),
        <Color>[
          theme.holderPalette.secondaryLight,
          theme.holderPalette.secondaryMid,
          theme.holderPalette.secondaryDark,
        ],
        stops: const <double>[0, 0.48, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
    _outline(
      canvas,
      hex,
      theme.holderPalette.secondaryDark,
      width: 1.4,
      alpha: 0.7,
    );
    final melted = (1 - l.progress).clamp(0.0, 1.0);
    _drawWaxPool(
      canvas,
      Offset(cx, cy),
      half * 0.64,
      depth * 0.42,
      0.16 + melted * 0.84,
    );
    _drawDrips(canvas, l, unit);
  }

  void _drawDrips(Canvas canvas, CandleSceneLayout l, CandleUnitLayout unit) {
    final spec = theme.dripBehavior;
    final melted = (1 - l.progress).clamp(0.0, 1.0);
    if (melted <= spec.startProgress) return;
    final h = l.h;
    final rng = math.Random(spec.seed + unit.index * 137);
    final clip = _bodyClipForUnit(unit, l);
    for (var i = 0; i < spec.count; i++) {
      final frac = 0.12 + rng.nextDouble() * 0.76;
      final start = spec.startProgress + rng.nextDouble() * 0.12;
      final lengthFactor = 0.65 + rng.nextDouble() * 0.55;
      final visible = ((melted - start) / math.max(0.05, 1 - start)).clamp(
        0.0,
        1.0,
      );
      if (visible <= 0) continue;
      final widthScale = theme.shape == CandleShape.roseSculpted
          ? 0.32 + 0.68 * l.progress
          : 1.0;
      final ax =
          unit.baseCenter.dx + (frac - 0.5) * unit.bodyWidth * widthScale;
      final startY = _dripStartY(unit, l, ax);
      final maxLen = math.min(
        unit.currentHeight * 0.88,
        unit.fullHeight * spec.maxLength * lengthFactor,
      );
      final gravityRun = math.pow(visible, spec.gravityExponent).toDouble();
      final len = maxLen * gravityRun;
      if (len < 2.5) continue;
      final bottomLimit = theme.shape == CandleShape.roseSculpted
          ? unit.baseY - h * 0.004
          : unit.baseY - h * 0.008;
      final bottomY = math.min(startY + len, bottomLimit);
      if (bottomY <= startY + 2) continue;
      final dripW = math.max(
        1.6,
        unit.bodyWidth * spec.width * (0.62 + 0.38 * visible),
      );

      canvas.save();
      if (clip != null) canvas.clipPath(clip);
      final swayWiggle =
          math.sin(visible * math.pi * 2.2 + i * 1.4) * dripW * 0.18;
      final stem = Path()
        ..moveTo(ax - dripW * 0.42, startY)
        ..cubicTo(
          ax - dripW * 0.46 + swayWiggle,
          startY + (bottomY - startY) * 0.45,
          ax - dripW * 0.48 - swayWiggle * 0.4,
          bottomY - dripW * 0.8,
          ax - dripW * 0.25,
          bottomY - dripW * 0.12,
        )
        ..quadraticBezierTo(
          ax,
          bottomY + dripW * 0.45,
          ax + dripW * 0.25,
          bottomY - dripW * 0.12,
        )
        ..cubicTo(
          ax + dripW * 0.48 + swayWiggle * 0.4,
          bottomY - dripW * 0.8,
          ax + dripW * 0.46 - swayWiggle,
          startY + (bottomY - startY) * 0.45,
          ax + dripW * 0.42,
          startY,
        )
        ..close();
      final gradientRect = Rect.fromLTRB(
        ax - dripW,
        startY,
        ax + dripW,
        bottomY + dripW,
      );
      canvas.drawPath(
        stem,
        _linearPaint(
          gradientRect,
          <Color>[theme.waxHighlight, theme.drip, theme.waxShadow],
          stops: const <double>[0, 0.45, 1],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      );
      // Hardening edge & glossy highlight.
      canvas.drawPath(
        stem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = theme.waxShadow.withValues(alpha: 0.45),
      );
      canvas.drawLine(
        Offset(ax - dripW * 0.18, startY + 2),
        Offset(ax - dripW * 0.20, math.max(startY + 3, bottomY - 3)),
        Paint()
          ..strokeWidth = math.max(0.8, dripW * 0.22)
          ..color = theme.waxHighlight.withValues(alpha: 0.58),
      );
      // Rounded hardened bead at the tip.
      final bead = Rect.fromCenter(
        center: Offset(ax + swayWiggle * 0.3, bottomY),
        width: dripW * 1.35,
        height: dripW * 1.65,
      );
      canvas.drawOval(
        bead,
        _linearPaint(
          bead,
          <Color>[
            Color.lerp(theme.waxHighlight, theme.drip, 0.35)!,
            theme.drip,
            theme.waxShadow,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bead.center.dx - dripW * 0.22, bottomY - dripW * 0.28),
          width: dripW * 0.45,
          height: dripW * 0.35,
        ),
        Paint()
          ..color = theme.waxHighlight.withValues(
            alpha: 0.62 - spec.hardening * 0.24,
          ),
      );
      canvas.restore();
    }
  }

  void _drawWick(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double burn,
  ) {
    final base = unit.wickBase;
    final top = unit.wickTop;
    final irregular = flameVisual == CandleFlameVisual.flicker
        ? _unitIrregular(unit)
        : 0.0;
    final curl = (0.35 + burn * 1.15) * unit.bodyWidth * 0.10;
    final curlX = irregular * unit.bodyWidth * 0.035;
    final charMix = (0.22 + burn * 0.78).clamp(0.0, 1.0);
    final color = Color.lerp(theme.wick, theme.wickCharred, charMix)!;
    final tip = Offset(top.dx + curlX, top.dy);
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx - curl * 0.25,
        (base.dy + tip.dy) / 2,
        tip.dx + curl * 0.35,
        tip.dy,
      );
    if (theme.shape == CandleShape.soyJar) {
      // Thicker crackling wood wick with a split charred tip.
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(2.6, unit.bodyWidth * 0.032)
          ..color = Color.lerp(theme.wick, theme.wickCharred, 0.45)!,
      );
      canvas.drawLine(
        Offset(tip.dx - 1.5, tip.dy + 1),
        Offset(tip.dx - unit.bodyWidth * 0.035, tip.dy - 2),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.8
          ..color = theme.wickCharred,
      );
      canvas.drawLine(
        Offset(tip.dx + 1.0, tip.dy + 1.5),
        Offset(tip.dx + unit.bodyWidth * 0.030, tip.dy - 1),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.6
          ..color = theme.wickCharred,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1.6, unit.bodyWidth * 0.024)
          ..color = color,
      );
    }
    // Glowing ember at the wick tip while lit.
    if (flameVisual != CandleFlameVisual.off) {
      final emberR = math.max(1.4, unit.bodyWidth * 0.018);
      canvas.drawCircle(
        tip,
        emberR,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              theme.flameCore,
              theme.flameOuter.withValues(alpha: 0.8),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: tip, radius: emberR * 1.5)),
      );
    }
  }

  void _drawFlame(
    Canvas canvas,
    CandleSceneLayout l,
    CandleUnitLayout unit,
    double intensity,
  ) {
    if (flameVisual == CandleFlameVisual.off) return;
    final irregular = flameVisual == CandleFlameVisual.flicker
        ? _unitIrregular(unit)
        : 0.0;
    final extinguishScale = (1 - extinguish.clamp(0.0, 1.0));
    final lift = extinguish.clamp(0.0, 1.0) * l.h * 0.045;
    final flameH =
        unit.flameHeight *
        flameScale *
        (0.55 + 0.45 * litAmount.clamp(0.0, 1.0)) *
        extinguishScale;
    final flameW =
        unit.flameWidth * flameScale * (0.88 + 0.12 * extinguishScale);
    if (flameH <= 1 || flameW <= 0.5) return;

    final anchor = Offset(
      unit.wickTop.dx + irregular * unit.bodyWidth * 0.03,
      unit.wickTop.dy - lift,
    );
    final lean =
        (sway * theme.flameSway + irregular * 0.05 * theme.flameSway) *
        unit.bodyWidth *
        0.28;
    final tip = Offset(anchor.dx + lean * 1.5, anchor.dy - flameH);
    final base = Offset(anchor.dx, anchor.dy + flameH * 0.05);

    // Halo glow around the flame.
    final haloCenter = Offset(
      anchor.dx + lean * 0.4,
      anchor.dy - flameH * 0.38,
    );
    final haloRadius = math.max(flameH * 1.15, flameW * 2.4);
    canvas.drawCircle(
      haloCenter,
      haloRadius,
      _radialPaint(
        haloCenter,
        haloRadius,
        <Color>[
          theme.flameHalo.withValues(alpha: 0.30 * intensity),
          theme.glow.withValues(alpha: 0.16 * intensity),
          Colors.transparent,
        ],
        stops: const <double>[0, 0.42, 1],
      ),
    );

    final outer = _flameOuterPath(
      base: base,
      tip: tip,
      width: flameW,
      height: flameH,
      lean: lean,
      style: theme.flameStyle,
    );
    canvas.drawPath(
      outer,
      _linearPaint(
        Rect.fromLTRB(
          anchor.dx - flameW * 1.4,
          tip.dy,
          anchor.dx + flameW * 1.4,
          base.dy,
        ),
        <Color>[
          theme.flameOuter,
          theme.flameMid,
          theme.flameOuter.withValues(alpha: 0.92),
        ],
        stops: const <double>[0, 0.55, 1],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ),
    );

    // Blue base (strong for Ocean, subtle for others).
    if (theme.flameBlueBase) {
      final blueBase = Path()
        ..moveTo(anchor.dx, anchor.dy - flameH * 0.30)
        ..cubicTo(
          anchor.dx + flameW * 0.72,
          anchor.dy - flameH * 0.10,
          anchor.dx + flameW * 0.46,
          anchor.dy + flameH * 0.03,
          anchor.dx,
          base.dy,
        )
        ..cubicTo(
          anchor.dx - flameW * 0.46,
          anchor.dy + flameH * 0.03,
          anchor.dx - flameW * 0.72,
          anchor.dy - flameH * 0.10,
          anchor.dx,
          anchor.dy - flameH * 0.30,
        )
        ..close();
      canvas.drawPath(
        blueBase,
        Paint()..color = theme.flameBlue.withValues(alpha: 0.72),
      );
      canvas.drawPath(
        blueBase,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = Colors.white.withValues(alpha: 0.35),
      );
    }

    // Layered inner body.
    final mid = _flameInnerPath(
      base: Offset(anchor.dx, base.dy - flameH * 0.04),
      tip: Offset(anchor.dx + lean * 0.9, anchor.dy - flameH * 0.68),
      width: flameW * 0.72,
      height: flameH * 0.70,
      style: theme.flameStyle,
    );
    canvas.drawPath(
      mid,
      _linearPaint(
        Rect.fromLTRB(
          anchor.dx - flameW,
          anchor.dy - flameH * 0.7,
          anchor.dx + flameW,
          anchor.dy,
        ),
        <Color>[
          theme.flameMid.withValues(alpha: 0.95),
          theme.flameCore.withValues(alpha: 0.94),
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ),
    );

    final core = _flameInnerPath(
      base: Offset(anchor.dx, base.dy - flameH * 0.07),
      tip: Offset(anchor.dx + lean * 0.55, anchor.dy - flameH * 0.42),
      width: flameW * 0.43,
      height: flameH * 0.46,
      style: theme.flameStyle,
    );
    canvas.drawPath(
      core,
      Paint()..color = theme.flameCore.withValues(alpha: 0.96),
    );

    if (theme.flameCrackle) {
      _drawCrackleSparks(
        canvas,
        l,
        anchor,
        flameW,
        flameH,
        irregular,
        intensity,
      );
    }
  }

  Path _flameOuterPath({
    required Offset base,
    required Offset tip,
    required double width,
    required double height,
    required double lean,
    required CandleFlameStyle style,
  }) {
    final cx = base.dx;
    switch (style) {
      case CandleFlameStyle.cracklingWide:
        // Wide wood-wick flame with irregular side tongues.
        return Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            cx + width * 1.45 + lean * 0.3,
            tip.dy + height * 0.22,
            cx + width * 1.10,
            base.dy - height * 0.16,
            cx + width * 0.60,
            base.dy,
          )
          ..quadraticBezierTo(
            cx,
            base.dy + height * 0.09,
            cx - width * 0.60,
            base.dy,
          )
          ..cubicTo(
            cx - width * 1.10,
            base.dy - height * 0.16,
            cx - width * 1.45 + lean * 0.3,
            tip.dy + height * 0.22,
            tip.dx,
            tip.dy,
          )
          ..close();
      case CandleFlameStyle.tallNarrow:
        return Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            cx + width * 0.58 + lean * 0.3,
            tip.dy + height * 0.28,
            cx + width * 0.95,
            base.dy - height * 0.20,
            cx + width * 0.52,
            base.dy,
          )
          ..quadraticBezierTo(
            cx,
            base.dy + height * 0.07,
            cx - width * 0.52,
            base.dy,
          )
          ..cubicTo(
            cx - width * 0.95,
            base.dy - height * 0.20,
            cx - width * 0.58 + lean * 0.3,
            tip.dy + height * 0.28,
            tip.dx,
            tip.dy,
          )
          ..close();
      case CandleFlameStyle.softSmall:
        return Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            cx + width * 0.92 + lean * 0.3,
            tip.dy + height * 0.30,
            cx + width * 1.02,
            base.dy - height * 0.16,
            cx + width * 0.44,
            base.dy,
          )
          ..quadraticBezierTo(
            cx,
            base.dy + height * 0.08,
            cx - width * 0.44,
            base.dy,
          )
          ..cubicTo(
            cx - width * 1.02,
            base.dy - height * 0.16,
            cx - width * 0.92 + lean * 0.3,
            tip.dy + height * 0.30,
            tip.dx,
            tip.dy,
          )
          ..close();
      case CandleFlameStyle.steadyBlueBase:
        return Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            cx + width * 0.95 + lean * 0.3,
            tip.dy + height * 0.28,
            cx + width * 1.12,
            base.dy - height * 0.18,
            cx + width * 0.62,
            base.dy,
          )
          ..quadraticBezierTo(
            cx,
            base.dy + height * 0.08,
            cx - width * 0.62,
            base.dy,
          )
          ..cubicTo(
            cx - width * 1.12,
            base.dy - height * 0.18,
            cx - width * 0.95 + lean * 0.3,
            tip.dy + height * 0.28,
            tip.dx,
            tip.dy,
          )
          ..close();
      case CandleFlameStyle.teardrop:
      case CandleFlameStyle.cluster:
        return Path()
          ..moveTo(tip.dx, tip.dy)
          ..cubicTo(
            cx + width * 1.08 + lean * 0.3,
            tip.dy + height * 0.30,
            cx + width * 1.04,
            base.dy - height * 0.16,
            cx + width * 0.50,
            base.dy,
          )
          ..quadraticBezierTo(
            cx,
            base.dy + height * 0.09,
            cx - width * 0.50,
            base.dy,
          )
          ..cubicTo(
            cx - width * 1.04,
            base.dy - height * 0.16,
            cx - width * 1.08 + lean * 0.3,
            tip.dy + height * 0.30,
            tip.dx,
            tip.dy,
          )
          ..close();
    }
  }

  Path _flameInnerPath({
    required Offset base,
    required Offset tip,
    required double width,
    required double height,
    required CandleFlameStyle style,
  }) {
    final cx = base.dx;
    final wide = style == CandleFlameStyle.cracklingWide ? 1.22 : 1.0;
    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        cx + width * wide,
        tip.dy + height * 0.32,
        cx + width * wide,
        base.dy - height * 0.12,
        cx,
        base.dy,
      )
      ..cubicTo(
        cx - width * wide,
        base.dy - height * 0.12,
        cx - width * wide,
        tip.dy + height * 0.32,
        tip.dx,
        tip.dy,
      )
      ..close();
  }

  void _drawCrackleSparks(
    Canvas canvas,
    CandleSceneLayout l,
    Offset anchor,
    double flameW,
    double flameH,
    double irregular,
    double intensity,
  ) {
    final t = flickerT;
    for (var i = 0; i < 4; i++) {
      final phase = (t * 2 + i * 0.27) % 1.0;
      if (phase < 0.15 || phase > 0.85) continue;
      final side = i.isEven ? -1.0 : 1.0;
      final rise = flameH * (0.45 + phase * 0.95);
      final drift =
          side * flameW * (0.55 + phase * 0.9) + irregular * flameW * 0.2;
      final pos = Offset(anchor.dx + drift, anchor.dy - rise);
      final alpha = math.sin(phase * math.pi).clamp(0.0, 1.0) * 0.8 * intensity;
      canvas.drawCircle(
        pos,
        math.max(0.8, flameW * 0.045 * (1 - phase * 0.4)),
        Paint()..color = theme.flameCore.withValues(alpha: alpha),
      );
      canvas.drawLine(
        pos + Offset(side * 1, -2),
        pos + Offset(side * 3.5, -5.5),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.9
          ..color = theme.flameMid.withValues(alpha: alpha * 0.75),
      );
    }
  }

  void _drawSmoke(Canvas canvas, CandleSceneLayout l) {
    if (smokeT >= 0.999) return;
    final t = smokeT.clamp(0.0, 1.0);
    final smokeColor = Color.lerp(
      const Color(0xFFD8D0C6),
      theme.tableShadow,
      0.35,
    )!;
    for (final unit in l.units) {
      final anchor = unit.wickTop;
      for (var i = 0; i < 3; i++) {
        final delay = i * 0.11;
        final local = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
        if (local <= 0.01) continue;
        final rise = l.h * (0.045 + 0.115 * local);
        final drift =
            (i - 1) * l.w * 0.014 +
            math.sin(local * math.pi * 2.2 + i * 1.4 + unit.phase) *
                l.w *
                0.028 *
                local;
        final wisp = Path()
          ..moveTo(anchor.dx, anchor.dy)
          ..cubicTo(
            anchor.dx - l.w * 0.012,
            anchor.dy - rise * 0.32,
            anchor.dx + drift * 0.8,
            anchor.dy - rise * 0.68,
            anchor.dx + drift,
            anchor.dy - rise,
          );
        final alpha = (1 - local) * (0.10 + 0.20 * math.sin(math.pi * local));
        canvas.drawPath(
          wisp,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 1.2 + local * 1.2
            ..color = smokeColor.withValues(alpha: alpha.clamp(0.0, 0.32)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CandleDynamicPainter oldDelegate) {
    return oldDelegate.theme != theme ||
        oldDelegate.progress != progress ||
        oldDelegate.flameVisual != flameVisual ||
        oldDelegate.flickerT != flickerT ||
        oldDelegate.sway != sway ||
        oldDelegate.flameScale != flameScale ||
        oldDelegate.glowBoost != glowBoost ||
        oldDelegate.extinguish != extinguish ||
        oldDelegate.litAmount != litAmount ||
        oldDelegate.smokeT != smokeT ||
        oldDelegate.isRunning != isRunning ||
        oldDelegate.isPaused != isPaused;
  }
}
