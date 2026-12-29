import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/hourglass_geometry.dart';
import 'package:focus/features/timer/domain/hourglass_theme.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/hourglass_painter.dart';

/// A realistic hourglass timer whose glass silhouette, frame, glass materials
/// and sand texture all come from the selected [HourglassTheme].
class RealisticHourglassTimer extends StatefulWidget {
  const RealisticHourglassTimer({
    super.key,
    required this.remainingDuration,
    required this.totalDuration,
    required this.isRunning,
    this.isPaused = false,
    this.themeStyle = HourglassThemeStyle.classicAmber,
    this.sessionType = SessionType.focus,
    this.size = 280,
    this.sandColor = HourglassSandColor.matchTheme,
    this.frameStyle = HourglassFrameStyle.matchTheme,
    this.particlesEnabled = true,
    this.accentColor,
  });

  final Duration remainingDuration;
  final Duration totalDuration;
  final bool isRunning;
  final bool isPaused;
  final HourglassThemeStyle themeStyle;
  final SessionType sessionType;
  final double size;
  final HourglassSandColor sandColor;
  final HourglassFrameStyle frameStyle;
  final bool particlesEnabled;
  final Color? accentColor;

  @override
  State<RealisticHourglassTimer> createState() =>
      _RealisticHourglassTimerState();
}

class _RealisticHourglassTimerState extends State<RealisticHourglassTimer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late HourglassTheme _theme;
  Duration _lastTick = Duration.zero;
  final List<FallingGrain> _pool = List<FallingGrain>.generate(
    140,
    (_) => FallingGrain(),
  );
  final math.Random _rng = math.Random(7);
  double _spawnCarry = 0;
  final ValueNotifier<int> _repaint = ValueNotifier<int>(0);

  HourglassTheme _resolveTheme() {
    return HourglassTheme.forStyle(widget.themeStyle).withOverrides(
      sandColor: widget.sandColor,
      frameStyle: widget.frameStyle,
      accentColor: widget.accentColor,
    );
  }

  @override
  void initState() {
    super.initState();
    _theme = _resolveTheme();
    _ticker = createTicker(_onTick);
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant RealisticHourglassTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldTheme = HourglassTheme.forStyle(oldWidget.themeStyle)
        .withOverrides(
          sandColor: oldWidget.sandColor,
          frameStyle: oldWidget.frameStyle,
          accentColor: oldWidget.accentColor,
        );
    _theme = _resolveTheme();
    final wasRunning = oldWidget.isRunning && !oldWidget.isPaused;
    final nowRunning = widget.isRunning && !widget.isPaused;
    final becameIdle = !widget.isRunning && !widget.isPaused && _isComplete;
    if (oldTheme != _theme ||
        becameIdle ||
        (oldWidget.totalDuration != widget.totalDuration &&
            widget.remainingDuration == widget.totalDuration)) {
      _clearParticles();
    }
    if (wasRunning != nowRunning ||
        oldWidget.remainingDuration != widget.remainingDuration ||
        oldWidget.totalDuration != widget.totalDuration ||
        oldTheme != _theme) {
      _syncTicker();
    }
    if (!wasRunning && nowRunning) {
      _lastTick = Duration.zero;
    }
  }

  void _syncTicker() {
    final shouldRun = widget.isRunning && !widget.isPaused && !_isComplete;
    if (shouldRun) {
      if (!_ticker.isActive) {
        _lastTick = Duration.zero;
        _ticker.start();
      }
    } else {
      if (_ticker.isActive) _ticker.stop();
      _lastTick = Duration.zero;
      _repaint.value++;
    }
  }

  bool get _isComplete =>
      widget.totalDuration.inMilliseconds > 0 &&
      widget.remainingDuration.inMilliseconds <= 0;

  double get _progress {
    final total = widget.totalDuration.inMilliseconds;
    if (total <= 0) return 0;
    return (widget.remainingDuration.inMilliseconds.clamp(0, total) / total)
        .toDouble();
  }

  void _clearParticles() {
    for (final p in _pool) {
      p.active = false;
      p.settled = false;
      p.opacity = 1.0;
      p.vx = 0;
      p.vy = 0;
      p.settleAge = 0;
    }
    _spawnCarry = 0;
  }

  int _fallingColorIndex() {
    final roll = _rng.nextDouble();
    switch (_theme.sandTexture) {
      case HourglassSandTexture.beachShell:
        if (roll < 0.16) return 3;
        if (roll < 0.32) return 0;
        return roll < 0.52 ? 1 : 2;
      case HourglassSandTexture.volcanicGlint:
        if (roll < 0.12) return 4;
        if (roll < 0.28) return 0;
        if (roll < 0.72) return 1;
        if (roll < 0.88) return 3;
        return 2;
      case HourglassSandTexture.fineShimmer:
        if (roll < 0.15) return 4;
        if (roll < 0.36) return 0;
        return roll < 0.84 ? 1 : 2;
      case HourglassSandTexture.royalPurple:
        if (roll < 0.10) return 4;
        if (roll < 0.30) return 0;
        if (roll < 0.84) return 1;
        return 2;
      case HourglassSandTexture.coarseGrain:
        if (roll < 0.12) return 3;
        if (roll < 0.30) return 0;
        return roll < 0.74 ? 1 : 2;
      case HourglassSandTexture.fineGolden:
        if (roll < 0.16) return 0;
        if (roll < 0.52) return 1;
        if (roll < 0.80) return 2;
        return roll < 0.90 ? 4 : 0;
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted) return;
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      _repaint.value++;
      return;
    }
    final dt = ((elapsed - _lastTick).inMicroseconds / 1000000.0).clamp(
      0.0,
      0.04,
    );
    _lastTick = elapsed;
    if (dt <= 0) return;

    final shouldRun = widget.isRunning && !widget.isPaused && !_isComplete;
    final g = _theme.geometryFor(widget.size);
    final rawP = _progress;
    final startY = g.upperSurfaceY(g.cx, rawP) + 1.5;
    final pile = g.pileMetrics(rawP);

    if (shouldRun && widget.particlesEnabled && rawP > 0.01 && rawP < 0.995) {
      final rate = 80 + _theme.grainDensity * 24;
      _spawnCarry += dt * rate;
      while (_spawnCarry >= 1) {
        _spawnCarry -= 1;
        _spawnOne(g, startY);
      }
    } else if (!widget.particlesEnabled) {
      if (_pool.any((p) => p.active)) _clearParticles();
    }

    const gravity = 900.0;
    for (final grain in _pool) {
      if (!grain.active) continue;
      if (grain.settled) {
        grain.settleAge += dt;
        final targetY = g.pileSurfaceY(grain.x, pile) - grain.radius;
        final dir = grain.x < g.cx ? -1.0 : 1.0;
        grain.vx += dir * 18 * dt;
        grain.vx *= 0.92;
        grain.x += grain.vx * dt;
        grain.y += (targetY - grain.y).clamp(-20.0, 20.0) * dt * 4;
        grain.x = g.clampX(grain.x, grain.y, margin: grain.radius * 0.3);
        grain.y = grain.y.clamp(
          g.topY + grain.radius * 0.3,
          g.botY - grain.radius * 0.3,
        );
        grain.opacity -= dt * 0.8;
        if (grain.opacity <= 0.02 || grain.settleAge > 1.2) {
          grain.active = false;
          grain.settled = false;
          grain.opacity = 1.0;
        }
        continue;
      }

      grain.vy += gravity * dt;
      grain.x += grain.vx * dt + math.sin(grain.y * 0.15 + grain.phase) * 0.05;
      grain.y += grain.vy * dt;

      final fallDist = (grain.y - startY).clamp(0.0, 400.0);
      grain.x +=
          math.sin(grain.phase * 6 + grain.y * 0.08) *
          (0.15 + fallDist * 0.002);

      // Keep every falling grain strictly inside the theme's glass profile,
      // including the narrow neck passage.
      grain.y = grain.y.clamp(
        g.topY + grain.radius * 0.35,
        g.botY - grain.radius * 0.35,
      );
      final hw = g.halfWidthAt(grain.y) - grain.radius * 0.35;
      if (hw <= 0.2) {
        grain.x = g.cx;
        if (grain.y > g.neckBottomY) {
          grain.vx *= 0.5;
        }
      } else {
        if (grain.x < g.cx - hw) {
          grain.x = g.cx - hw;
          grain.vx = grain.vx.abs() * 0.2;
        } else if (grain.x > g.cx + hw) {
          grain.x = g.cx + hw;
          grain.vx = -grain.vx.abs() * 0.2;
        }
      }

      final surfaceY = g.pileSurfaceY(grain.x, pile) - grain.radius;
      if (grain.y >= surfaceY) {
        grain.y = surfaceY.clamp(g.neckBottomY, g.botY);
        grain.y = grain.y.clamp(
          g.topY + grain.radius * 0.3,
          g.botY - grain.radius * 0.3,
        );
        if (grain.vy > 120 && _rng.nextDouble() < 0.45) {
          grain.vy = -grain.vy * 0.15;
          grain.vx = (grain.x < g.cx ? -1 : 1) * (10 + _rng.nextDouble() * 25);
          grain.y += grain.vy * dt;
          grain.y = grain.y.clamp(g.topY, g.botY);
        } else {
          grain.settled = true;
          grain.settleAge = 0;
          grain.vx = (grain.x < g.cx ? -1 : 1) * (8 + _rng.nextDouble() * 18);
          grain.vy = 0;
        }
        grain.x = g.clampX(grain.x, grain.y, margin: grain.radius * 0.25);
      }
    }

    if (!shouldRun) {
      final anyMoving = _pool.any((p) => p.active);
      if (!anyMoving && _ticker.isActive) {
        _ticker.stop();
        _lastTick = Duration.zero;
      }
    }

    _repaint.value++;
  }

  void _spawnOne(HourglassGeometry g, double startY) {
    final grain = _pool.firstWhere((p) => !p.active, orElse: () => _pool.first);
    final scale = (widget.size / 280.0).clamp(0.42, 1.6);
    grain.active = true;
    grain.settled = false;
    grain.opacity = 1.0;
    grain.settleAge = 0;
    grain.x = g.cx + (_rng.nextDouble() * 2 - 1) * g.neckW * 0.35;
    grain.y = startY + _rng.nextDouble() * 2;
    grain.vx = (_rng.nextDouble() * 2 - 1) * 6;
    grain.vy = 20 + _rng.nextDouble() * 30;
    grain.radius = _theme.grainSize * scale * (0.55 + _rng.nextDouble() * 0.75);
    grain.colorIndex = _fallingColorIndex();
    grain.phase = _rng.nextDouble() * math.pi * 2;
  }

  @override
  void dispose() {
    if (_ticker.isActive) _ticker.stop();
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final activeRunning = widget.isRunning && !widget.isPaused && !_isComplete;
    final grains = generateHourglassGrains(
      theme: _theme,
      progress: progress,
      isRunning: activeRunning && widget.particlesEnabled,
      flowT: (_ticker.isActive ? (_lastTick.inMilliseconds / 1000.0) : 0.0),
      size: widget.size,
    );

    return Semantics(
      label: 'Hourglass timer',
      value: '${(progress * 100).round()} percent remaining',
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size * 1.28,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Static backdrop: ambient light, contact shadow, rear frame.
              RepaintBoundary(
                child: CustomPaint(
                  painter: HourglassBackdropPainter(theme: _theme),
                  isComplex: true,
                  willChange: false,
                ),
              ),
              // Bulk sand and static grains change only with timer progress.
              RepaintBoundary(
                child: CustomPaint(
                  painter: HourglassSandPainter(
                    theme: _theme,
                    grains: grains,
                    progress: progress,
                  ),
                  isComplex: true,
                  willChange: false,
                ),
              ),
              // Only the moving/falling stream repaints every animation frame.
              RepaintBoundary(
                child: CustomPaint(
                  painter: HourglassFallingGrainsPainter(
                    theme: _theme,
                    fallingGrains: widget.particlesEnabled
                        ? _pool
                        : const <FallingGrain>[],
                    repaint: _repaint,
                  ),
                  isComplex: false,
                  willChange: true,
                ),
              ),
              // Static front layer: glass tint, thickness, reflections, frame.
              RepaintBoundary(
                child: CustomPaint(
                  painter: HourglassFrontPainter(theme: _theme),
                  isComplex: true,
                  willChange: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
