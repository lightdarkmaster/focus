import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Silhouette family of an hourglass glass vessel.
enum HourglassGlassShape {
  classicRounded,
  oceanTeardrop,
  forestWide,
  roseCurvy,
  obsidianConical,
  royalPear,
}

/// Solid sand pile dimensions shared by painting and falling-grain physics.
class HourglassPileMetrics {
  const HourglassPileMetrics({
    required this.peakY,
    required this.slope,
    required this.fillLevelY,
  });

  final double peakY;
  final double slope;
  final double fillLevelY;
}

/// Resolved glass and sand geometry for one theme at one render size.
///
/// Every sand surface, pile, falling-grain clamp and clip path is derived from
/// [glassPath], so changing a theme's glass profile automatically changes all
/// sand placement without allowing grain leaks outside the glass.
class HourglassGeometry {
  HourglassGeometry({
    required this.width,
    required this.height,
    required this.cx,
    required this.midY,
    required this.topY,
    required this.botY,
    required this.neckTopY,
    required this.neckBottomY,
    required this.bulbW,
    required this.neckW,
    required this.glassShape,
    required this.reposeDegrees,
  });

  factory HourglassGeometry.resolve({
    required double size,
    required HourglassGlassShape glassShape,
    required double glassTop,
    required double glassBottom,
    required double bulbWidth,
    required double neckWidth,
    required double neckLength,
    required double reposeAngle,
  }) {
    final width = size;
    final height = size * 1.28;
    final cx = width / 2;
    final topY = height * glassTop;
    final botY = height * glassBottom;
    final midY = (topY + botY) / 2;
    final glassHeight = botY - topY;
    final neckHeight = glassHeight * neckLength;
    return HourglassGeometry(
      width: width,
      height: height,
      cx: cx,
      midY: midY,
      topY: topY,
      botY: botY,
      neckTopY: midY - neckHeight / 2,
      neckBottomY: midY + neckHeight / 2,
      bulbW: width * bulbWidth,
      neckW: width * neckWidth,
      glassShape: glassShape,
      reposeDegrees: reposeAngle,
    );
  }

  final double width;
  final double height;
  final double cx;
  final double midY;
  final double topY;
  final double botY;
  final double neckTopY;
  final double neckBottomY;

  /// Maximum glass half-width in pixels.
  final double bulbW;

  /// Glass half-width in pixels through the narrow neck.
  final double neckW;

  final HourglassGlassShape glassShape;
  final double reposeDegrees;

  double get glassHeight => botY - topY;
  double get upperHeight => neckTopY - topY;
  double get lowerHeight => botY - neckBottomY;

  /// Width factor from the outer rim (t=0) to the neck (t=1), 0..1.
  double profileFactor(double t) {
    final value = t.clamp(0.0, 1.0);
    switch (glassShape) {
      case HourglassGlassShape.classicRounded:
        const rim = 0.82;
        if (value < 0.16) return rim + (1 - rim) * _smooth(value / 0.16);
        final u = (value - 0.16) / 0.84;
        return math.pow(math.cos(u * math.pi / 2), 0.82).toDouble();
      case HourglassGlassShape.oceanTeardrop:
        const rim = 0.38;
        if (value < 0.34) return rim + (1 - rim) * _smooth(value / 0.34);
        final u = (value - 0.34) / 0.66;
        return math.pow(math.cos(u * math.pi / 2), 1.2).toDouble();
      case HourglassGlassShape.forestWide:
        const rim = 0.90;
        if (value < 0.12) return rim + (1 - rim) * _smooth(value / 0.12);
        final u = (value - 0.12) / 0.88;
        return math.pow(math.cos(u * math.pi / 2), 0.58).toDouble();
      case HourglassGlassShape.roseCurvy:
        const rim = 0.45;
        if (value < 0.26) return rim + (1 - rim) * _smooth(value / 0.26);
        final u = (value - 0.26) / 0.74;
        // A subtle S-curve makes the bulb silhouette curvier than a plain cos.
        final bell = math.pow(math.cos(u * math.pi / 2), 0.95).toDouble();
        final pinch = 1 - 0.16 * math.sin(u * math.pi);
        return (bell * pinch).clamp(0.0, 1.0);
      case HourglassGlassShape.obsidianConical:
        const rim = 1.0;
        // Straight conical sides: full rim to sharp neck.
        return (rim * (1 - value)).clamp(0.0, 1.0);
      case HourglassGlassShape.royalPear:
        const rim = 0.62;
        if (value < 0.30) return rim + (1 - rim) * _smooth(value / 0.30);
        final u = (value - 0.30) / 0.70;
        return math.pow(math.cos(u * math.pi / 2), 0.88).toDouble();
    }
  }

  double _smooth(double t) {
    final v = t.clamp(0.0, 1.0);
    return v * v * (3 - 2 * v);
  }

  /// Half-width of the glass interior at [y], matching [glassPath] exactly.
  double halfWidthAt(double y) {
    if (y < topY || y > botY) return 0;
    if (y >= neckTopY && y <= neckBottomY) return neckW;
    if (y < neckTopY) {
      final t = ((y - topY) / math.max(0.0001, neckTopY - topY)).clamp(
        0.0,
        1.0,
      );
      return neckW + (bulbW - neckW) * profileFactor(t);
    }
    final t = ((botY - y) / math.max(0.0001, botY - neckBottomY)).clamp(
      0.0,
      1.0,
    );
    return neckW + (bulbW - neckW) * profileFactor(t);
  }

  /// The exact glass outline used for painting, clipping and hit tests.
  late final Path glassPath = _buildGlassPath();

  Path _buildGlassPath() {
    const steps = 30;
    final path = Path();
    final topHalf = halfWidthAt(topY);
    path.moveTo(cx - topHalf, topY);
    for (var i = 1; i <= steps; i++) {
      final y = topY + (neckTopY - topY) * (i / steps);
      path.lineTo(cx - halfWidthAt(y), y);
    }
    path.lineTo(cx - neckW, neckBottomY);
    for (var i = 1; i <= steps; i++) {
      final y = neckBottomY + (botY - neckBottomY) * (i / steps);
      path.lineTo(cx - halfWidthAt(y), y);
    }
    final bottomHalf = halfWidthAt(botY);
    path.lineTo(cx + bottomHalf, botY);
    for (var i = steps - 1; i >= 0; i--) {
      final y = neckBottomY + (botY - neckBottomY) * (i / steps);
      path.lineTo(cx + halfWidthAt(y), y);
    }
    path.lineTo(cx + neckW, neckTopY);
    for (var i = steps - 1; i >= 0; i--) {
      final y = topY + (neckTopY - topY) * (i / steps);
      path.lineTo(cx + halfWidthAt(y), y);
    }
    path.close();
    return path;
  }

  late final Path _upperChamber = _buildUpperChamber();
  late final Path _lowerChamber = _buildLowerChamber();

  Path _buildUpperChamber() {
    final rect = Path()
      ..addRect(
        Rect.fromLTRB(cx - bulbW - 4, topY - 2, cx + bulbW + 4, neckTopY + 0.5),
      );
    return Path.combine(PathOperation.intersect, glassPath, rect);
  }

  Path _buildLowerChamber() {
    final rect = Path()
      ..addRect(
        Rect.fromLTRB(
          cx - bulbW - 4,
          neckBottomY - 0.5,
          cx + bulbW + 4,
          botY + 2,
        ),
      );
    return Path.combine(PathOperation.intersect, glassPath, rect);
  }

  Path get upperChamberPath => _upperChamber;
  Path get lowerChamberPath => _lowerChamber;

  /// Height of the upper sand surface at [x] for [progress] remaining (0..1).
  double upperSurfaceY(double x, double progress) {
    final p = progress.clamp(0.0, 1.0);
    final inset = math.max(1.5, height * 0.011);
    final base = neckTopY - inset - (upperHeight - inset * 1.6) * p;
    final drain = (1 - p).clamp(0.0, 1.0);
    final funnelDepth = height * 0.045 * drain * (0.35 + 0.65 * p);
    final dx = (x - cx).abs();
    final width = math.max(1.0, bulbW * 0.78);
    final t = (dx / width).clamp(0.0, 1.0);
    final funnel = funnelDepth * math.pow(1 - t, 2.2).toDouble();
    return (base + funnel).clamp(topY + inset, neckTopY - 1);
  }

  /// Pile shape for [progress] remaining (0 = full lower bulb, 1 = empty).
  HourglassPileMetrics pileMetrics(double progress) {
    final p = (1 - progress.clamp(0.0, 1.0));
    final inset = math.max(1.5, height * 0.011);
    final lowerTop = neckBottomY + inset;
    final maxDepth = math.max(0.0, (botY - lowerTop - inset) * p);
    final peakY = botY - maxDepth;
    final slope = math.tan(reposeDegrees * math.pi / 180);
    var fillLevelY = botY + 2.0;
    for (double y = peakY; y <= botY; y += 1.5) {
      final hw = halfWidthAt(y) * 0.96;
      final coneHalf = (y - peakY) / slope;
      if (coneHalf >= hw) {
        fillLevelY = y;
        break;
      }
    }
    return HourglassPileMetrics(
      peakY: peakY,
      slope: slope,
      fillLevelY: fillLevelY,
    );
  }

  double pileSurfaceY(double x, HourglassPileMetrics pile) {
    final dx = (x - cx).abs();
    final coneY = pile.peakY + dx * pile.slope;
    if (pile.fillLevelY <= botY) {
      final overflowSurface = pile.fillLevelY - (botY - pile.fillLevelY) * 0.08;
      final capped = math.min(coneY, overflowSurface);
      return math.max(pile.peakY, capped);
    }
    return math.max(pile.peakY, coneY);
  }

  Path upperSandPath(double progress) {
    if (progress <= 0.002) return Path();
    final region = Path();
    final left = cx - bulbW - 4;
    final right = cx + bulbW + 4;
    region.moveTo(left, upperSurfaceY(left, progress));
    for (double x = left; x <= right; x += 2) {
      region.lineTo(x, upperSurfaceY(x, progress));
    }
    region.lineTo(right, neckTopY + 2);
    region.lineTo(left, neckTopY + 2);
    region.close();
    return Path.combine(PathOperation.intersect, upperChamberPath, region);
  }

  Path lowerSandPath(double progress) {
    final pile = pileMetrics(progress);
    if (pile.peakY >= botY - 0.5) return Path();
    final region = Path();
    final left = cx - bulbW - 4;
    final right = cx + bulbW + 4;
    region.moveTo(left, pileSurfaceY(left, pile));
    for (double x = left; x <= right; x += 2) {
      region.lineTo(x, pileSurfaceY(x, pile));
    }
    region.lineTo(right, botY + 2);
    region.lineTo(left, botY + 2);
    region.close();
    return Path.combine(PathOperation.intersect, lowerChamberPath, region);
  }

  /// True when [x],[y] lies inside the glass, optionally inset by [margin].
  bool containsPoint(double x, double y, {double margin = 0}) {
    if (y < topY + margin || y > botY - margin) return false;
    final hw = halfWidthAt(y) - margin;
    if (hw <= 0) return false;
    return (x - cx).abs() <= hw;
  }

  /// Clamps [x] to stay inside the glass at [y] minus [margin].
  double clampX(double x, double y, {double margin = 0}) {
    final hw = math.max(0.0, halfWidthAt(y) - margin);
    if (hw <= 0) return cx;
    return x.clamp(cx - hw, cx + hw);
  }
}
