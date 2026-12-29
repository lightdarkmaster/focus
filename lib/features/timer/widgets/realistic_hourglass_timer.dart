import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/hourglass_theme.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/hourglass_painter.dart';

/// A realistic hourglass timer whose sand grain population represents
/// the remaining timer duration.
class RealisticHourglassTimer extends StatefulWidget {
  const RealisticHourglassTimer({
    super.key,
    required this.remainingDuration,
    required this.totalDuration,
    required this.isRunning,
    this.isPaused = false,
    this.themeStyle = HourglassThemeStyle.classicHourglass,
    this.sessionType = SessionType.focus,
    this.size = 280,
    this.sandColor = HourglassSandColor.golden,
    this.frameStyle = HourglassFrameStyle.wood,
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
  Duration _lastTick = Duration.zero;
  final List<FallingGrain> _pool = List<FallingGrain>.generate(
    140,
    (_) => FallingGrain(),
  );
  final math.Random _rng = math.Random(7);
  double _spawnCarry = 0;
  final ValueNotifier<int> _repaint = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant RealisticHourglassTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasRunning = oldWidget.isRunning && !oldWidget.isPaused;
    final nowRunning = widget.isRunning && !widget.isPaused;
    // Reset/empty state: clear particles.
    final becameIdle =
        !widget.isRunning &&
        !widget.isPaused &&
        widget.remainingDuration == widget.totalDuration;
    final completed = _isComplete;
    if (completed ||
        becameIdle ||
        (oldWidget.totalDuration != widget.totalDuration &&
            widget.remainingDuration == widget.totalDuration)) {
      _clearParticles();
    }
    if (wasRunning != nowRunning ||
        oldWidget.remainingDuration != widget.remainingDuration ||
        oldWidget.totalDuration != widget.totalDuration) {
      _syncTicker();
    }
    // When resuming, avoid a dt jump.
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
      // still repaint once to show frozen state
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
    final g = HourglassGeometry.of(widget.size);
    final rawP = _progress;
    final p = rawP * 0.82;
    final startY = _upperSurfaceYFor(g.cx, g, p) + 1.5;

    if (shouldRun && widget.particlesEnabled && rawP > 0.01 && rawP < 0.995) {
      // spawn rate ~90 grains/sec
      _spawnCarry += dt * 95;
      while (_spawnCarry >= 1) {
        _spawnCarry -= 1;
        _spawnOne(g, startY);
      }
    } else if (!widget.particlesEnabled) {
      // keep pool clear when disabled
      if (_pool.any((p) => p.active)) _clearParticles();
    }

    const gravity = 900.0;
    for (final grain in _pool) {
      if (!grain.active) continue;
      if (grain.settled) {
        grain.settleAge += dt;
        // slide/tumble down slope then fade
        final pileNow = _pileMetricsFor(g, p);
        final targetY = _pileSurfaceYFor(grain.x, g, pileNow) - grain.radius;
        final dir = grain.x < g.cx ? -1.0 : 1.0;
        grain.vx += dir * 18 * dt;
        grain.vx *= 0.92;
        grain.x += grain.vx * dt;
        grain.y += (targetY - grain.y).clamp(-20.0, 20.0) * dt * 4;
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

      // slight sideways jitter increasing with fall distance
      final fallDist = (grain.y - startY).clamp(0.0, 400.0);
      grain.x +=
          (math.sin(grain.phase * 6 + grain.y * 0.08) *
          (0.15 + fallDist * 0.002));

      // keep within neck/glass horizontally
      final hw = g.halfWidthAt(grain.y) * 0.92;
      if (grain.x < g.cx - hw) {
        grain.x = g.cx - hw;
        grain.vx = grain.vx.abs() * 0.2;
      }
      if (grain.x > g.cx + hw) {
        grain.x = g.cx + hw;
        grain.vx = -grain.vx.abs() * 0.2;
      }

      final pileNow = _pileMetricsFor(g, p);
      final surfaceY = _pileSurfaceYFor(grain.x, g, pileNow) - grain.radius;
      if (grain.y >= surfaceY) {
        grain.y = surfaceY;
        // impact: small bounce then settle
        if (grain.vy > 120 && _rng.nextDouble() < 0.45) {
          grain.vy = -grain.vy * 0.15;
          grain.vx = (grain.x < g.cx ? -1 : 1) * (10 + _rng.nextDouble() * 25);
          grain.y += grain.vy * dt;
        } else {
          grain.settled = true;
          grain.settleAge = 0;
          grain.vx = (grain.x < g.cx ? -1 : 1) * (8 + _rng.nextDouble() * 18);
          grain.vy = 0;
        }
      }
    }

    // when not running, let settling grains finish but don't spawn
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
    grain.active = true;
    grain.settled = false;
    grain.opacity = 1.0;
    grain.settleAge = 0;
    grain.x = g.cx + (_rng.nextDouble() * 2 - 1) * g.neckW * 0.35;
    grain.y = startY + _rng.nextDouble() * 2;
    grain.vx = (_rng.nextDouble() * 2 - 1) * 6;
    grain.vy = 20 + _rng.nextDouble() * 30;
    grain.radius = 0.6 + _rng.nextDouble() * 1.2;
    grain.colorIndex = _rng.nextInt(3);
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
    final isRunning = widget.isRunning && !widget.isPaused && !_isComplete;
    final baseTheme = HourglassThemeData.forStyle(widget.themeStyle);
    final theme = baseTheme.withOverrides(
      sandColor: widget.sandColor,
      frameStyle: widget.frameStyle,
      accent: widget.accentColor,
    );

    final grains = generateHourglassGrains(
      theme: theme,
      progress: progress,
      isRunning: isRunning && widget.particlesEnabled,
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
          child: CustomPaint(
            painter: HourglassParticlePainter(
              theme: theme,
              grains: grains,
              progress: progress,
              isRunning: isRunning,
              flowT: 0,
              fallingGrains: widget.particlesEnabled
                  ? _pool
                  : const <FallingGrain>[],
              repaint: _repaint,
            ),
          ),
        ),
      ),
    );
  }
}

// Local helpers mirroring painter geometry for simulation.
class _PileMetricsSim {
  const _PileMetricsSim({required this.peakY, required this.slope});
  final double peakY;
  final double slope;
}

_PileMetricsSim _pileMetricsFor(HourglassGeometry g, double p) {
  final slope = math.tan(33 * math.pi / 180);
  final maxDepth = (g.botY - g.midY - 10) * (1 - p);
  final peakY = g.botY - maxDepth;
  return _PileMetricsSim(peakY: peakY, slope: slope);
}

double _upperSurfaceYFor(double x, HourglassGeometry g, double p) {
  final base = g.midY - 4 - (g.midY - g.topY - 10) * p;
  final drain = (1 - p).clamp(0.0, 1.0);
  final funnelDepth = g.height * 0.055 * drain * (0.25 + 0.75 * p);
  final dx = (x - g.cx).abs();
  final width = g.bulbW * 0.75;
  final t = (dx / width).clamp(0.0, 1.0);
  final funnel = funnelDepth * math.pow(1 - t, 2.2).toDouble();
  return (base + funnel).clamp(g.topY, g.midY - 1);
}

double _pileSurfaceYFor(double x, HourglassGeometry g, _PileMetricsSim pile) {
  final dx = (x - g.cx).abs();
  return math.max(pile.peakY, pile.peakY + dx * pile.slope);
}
