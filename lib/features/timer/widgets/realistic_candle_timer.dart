import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

/// Visual theme for the physical candle.
class CandleVisualTheme {
  const CandleVisualTheme({
    required this.name,
    required this.waxTop,
    required this.waxMid,
    required this.waxShadow,
    required this.waxHighlight,
    required this.drip,
    required this.pool,
    required this.wick,
    required this.flameCore,
    required this.flameMid,
    required this.flameOuter,
    required this.glow,
    required this.backgroundGlow,
    required this.tableShadow,
  });

  final String name;
  final Color waxTop;
  final Color waxMid;
  final Color waxShadow;
  final Color waxHighlight;
  final Color drip;
  final Color pool;
  final Color wick;
  final Color flameCore;
  final Color flameMid;
  final Color flameOuter;
  final Color glow;
  final Color backgroundGlow;
  final Color tableShadow;

  static CandleVisualTheme forStyle(CandleThemeStyle style) {
    switch (style) {
      case CandleThemeStyle.classicIvory:
        return const CandleVisualTheme(
          name: 'Classic Ivory',
          waxTop: Color(0xFFF7F0E2),
          waxMid: Color(0xFFEBDCC4),
          waxShadow: Color(0xFFCDB894),
          waxHighlight: Color(0xFFFFFBF4),
          drip: Color(0xFFF0E4CC),
          pool: Color(0xFFE8D8B8),
          wick: Color(0xFF3D342B),
          flameCore: Color(0xFFFFF6C9),
          flameMid: Color(0xFFF6C15E),
          flameOuter: Color(0xFFE07A3A),
          glow: Color(0xFFFFC86A),
          backgroundGlow: Color(0xFFE6A756),
          tableShadow: Color(0xFF2A1D12),
        );
      case CandleThemeStyle.goldenAmber:
        return const CandleVisualTheme(
          name: 'Golden Amber',
          waxTop: Color(0xFFF2D39A),
          waxMid: Color(0xFFDFA855),
          waxShadow: Color(0xFFB7772E),
          waxHighlight: Color(0xFFFFEEBF),
          drip: Color(0xFFEBC06D),
          pool: Color(0xFFDFA355),
          wick: Color(0xFF3A2A18),
          flameCore: Color(0xFFFFF2B8),
          flameMid: Color(0xFFFFBE52),
          flameOuter: Color(0xFFE36A24),
          glow: Color(0xFFFFB44A),
          backgroundGlow: Color(0xFFD98A3A),
          tableShadow: Color(0xFF2A1A0A),
        );
      case CandleThemeStyle.midnightBlack:
        return const CandleVisualTheme(
          name: 'Midnight Black',
          waxTop: Color(0xFF5A5A62),
          waxMid: Color(0xFF34343B),
          waxShadow: Color(0xFF17171B),
          waxHighlight: Color(0xFF8A8A93),
          drip: Color(0xFF4A4A52),
          pool: Color(0xFF3A3A42),
          wick: Color(0xFF1A1A1A),
          flameCore: Color(0xFFFFF7D6),
          flameMid: Color(0xFFF2C36A),
          flameOuter: Color(0xFFD98B45),
          glow: Color(0xFFF0C06A),
          backgroundGlow: Color(0xFFB8A06A),
          tableShadow: Color(0xFF0A0A0C),
        );
      case CandleThemeStyle.lavender:
        return const CandleVisualTheme(
          name: 'Lavender',
          waxTop: Color(0xFFE9DFF6),
          waxMid: Color(0xFFCDB9E6),
          waxShadow: Color(0xFF9679B8),
          waxHighlight: Color(0xFFF8F2FF),
          drip: Color(0xFFDDCCEF),
          pool: Color(0xFFD2C0E8),
          wick: Color(0xFF3D3345),
          flameCore: Color(0xFFFFF4D8),
          flameMid: Color(0xFFF2BF72),
          flameOuter: Color(0xFFE07A52),
          glow: Color(0xFFE6B7FF),
          backgroundGlow: Color(0xFFB58FD6),
          tableShadow: Color(0xFF261A2E),
        );
      case CandleThemeStyle.rose:
        return const CandleVisualTheme(
          name: 'Rose',
          waxTop: Color(0xFFF7DEE1),
          waxMid: Color(0xFFE7B8C0),
          waxShadow: Color(0xFFC07A88),
          waxHighlight: Color(0xFFFFF2F4),
          drip: Color(0xFFF0CCD2),
          pool: Color(0xFFE6BFC8),
          wick: Color(0xFF4A3034),
          flameCore: Color(0xFFFFF5D0),
          flameMid: Color(0xFFF5BF6A),
          flameOuter: Color(0xFFE0704A),
          glow: Color(0xFFFFB8A8),
          backgroundGlow: Color(0xFFD88A8A),
          tableShadow: Color(0xFF2E1A1C),
        );
      case CandleThemeStyle.forestGreen:
        return const CandleVisualTheme(
          name: 'Forest Green',
          waxTop: Color(0xFFDCE8D6),
          waxMid: Color(0xFFAFC2A0),
          waxShadow: Color(0xFF6F8A63),
          waxHighlight: Color(0xFFF0F7EC),
          drip: Color(0xFFC9D8BE),
          pool: Color(0xFFB9CCA8),
          wick: Color(0xFF2F362C),
          flameCore: Color(0xFFFFF4C8),
          flameMid: Color(0xFFF2C060),
          flameOuter: Color(0xFFDE7A3A),
          glow: Color(0xFFE8C87A),
          backgroundGlow: Color(0xFF8FA87A),
          tableShadow: Color(0xFF182018),
        );
    }
    throw ArgumentError.value(style, 'style', 'Unsupported candle theme');
  }

  CandleVisualTheme forSession(SessionType type) {
    // Breaks use a calmer atmosphere while keeping the chosen wax identity.
    if (type == SessionType.focus || type == SessionType.custom) return this;
    final isLong = type == SessionType.longBreak;
    return CandleVisualTheme(
      name: name,
      waxTop: waxTop,
      waxMid: waxMid,
      waxShadow: waxShadow,
      waxHighlight: waxHighlight,
      drip: drip,
      pool: pool,
      wick: wick,
      flameCore: isLong ? const Color(0xFFEAF6FF) : const Color(0xFFFFF2D8),
      flameMid: isLong ? const Color(0xFF9FD0E8) : const Color(0xFFF0C98A),
      flameOuter: isLong ? const Color(0xFF6FAFD0) : const Color(0xFFD89A62),
      glow: isLong ? const Color(0xFF9CC8E8) : const Color(0xFFE8C89A),
      backgroundGlow: isLong
          ? const Color(0xFF7FAEC8)
          : const Color(0xFFD0A878),
      tableShadow: tableShadow,
    );
  }
}

enum _FlameVisual { off, calm, flicker }

/// A realistic, physical candle whose visible wax height represents the
/// remaining timer duration.
///
/// Time math is owned by the timer engine; this widget only renders
/// [remainingDuration] / [totalDuration].
class RealisticCandleTimer extends StatefulWidget {
  const RealisticCandleTimer({
    super.key,
    required this.remainingDuration,
    required this.totalDuration,
    required this.isRunning,
    this.isPaused = false,
    this.onAnimationComplete,
    this.themeStyle = CandleThemeStyle.classicIvory,
    this.flameStyle = CandleAnimation.gentle,
    this.sessionType = SessionType.focus,
    this.size = 280,
  });

  /// Remaining time. The candle height is derived from this value.
  final Duration remainingDuration;

  /// Total configured session duration.
  final Duration totalDuration;

  /// Whether the timer is actively running (melting/flickering).
  final bool isRunning;

  /// Whether the session is paused (flame stays visible but calm).
  final bool isPaused;

  /// Called after the extinguish animation finishes when the candle is spent.
  final VoidCallback? onAnimationComplete;

  final CandleThemeStyle themeStyle;
  final CandleAnimation flameStyle;
  final SessionType sessionType;
  final double size;

  @override
  State<RealisticCandleTimer> createState() => _RealisticCandleTimerState();
}

class _RealisticCandleTimerState extends State<RealisticCandleTimer>
    with TickerProviderStateMixin {
  late final AnimationController _flickerController;
  late final AnimationController _meltController;
  late final AnimationController _extinguishController;
  late final AnimationController _lightController;

  double _meltFrom = 1;
  double _meltTo = 1;
  bool _wasComplete = false;
  bool _completionNotified = false;

  @override
  void initState() {
    super.initState();
    _flickerController = AnimationController(vsync: this);
    _meltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _extinguishController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      value: 1,
    );

    final initial = _remainingProgress;
    _meltFrom = initial;
    _meltTo = initial;
    _meltController.value = 1;
    _wasComplete = _isComplete;
    if (_isComplete) {
      // Render an already-completed candle as fully extinguished.
      _extinguishController.value = 1;
      _completionNotified = true;
    }
    _syncVisuals(animateMelt: false);
  }

  @override
  void didUpdateWidget(covariant RealisticCandleTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldProgress = _progressFor(
      oldWidget.remainingDuration,
      oldWidget.totalDuration,
    );
    final newProgress = _remainingProgress;
    final progressChanged = (oldProgress - newProgress).abs() > 0.0005;
    final durationChanged = oldWidget.totalDuration != widget.totalDuration;
    final runningChanged = oldWidget.isRunning != widget.isRunning;

    if (progressChanged || durationChanged) {
      _animateMeltTo(newProgress);
    }

    // When a fresh session starts (idle/complete -> running with full candle),
    // relight smoothly.
    final wasIdleOrDone =
        !oldWidget.isRunning ||
        _progressFor(oldWidget.remainingDuration, oldWidget.totalDuration) <=
            0.001;
    final isFreshStart =
        widget.isRunning &&
        wasIdleOrDone &&
        newProgress > 0.98 &&
        !_wasComplete;
    if (isFreshStart) {
      _lightController.forward(from: 0);
      _extinguishController.value = 0;
      _completionNotified = false;
    }

    if (runningChanged ||
        oldWidget.flameStyle != widget.flameStyle ||
        oldWidget.themeStyle != widget.themeStyle ||
        progressChanged ||
        durationChanged) {
      _syncVisuals(animateMelt: false);
    }

    // Completion: extinguish once.
    if (_isComplete && !_wasComplete) {
      _wasComplete = true;
      _onCompleted();
    } else if (!_isComplete) {
      _wasComplete = false;
      if (newProgress > 0.01) _completionNotified = false;
    }
  }

  double _progressFor(Duration remaining, Duration total) {
    final totalMs = total.inMilliseconds;
    if (totalMs <= 0) return 0;
    final remainingMs = remaining.inMilliseconds.clamp(0, totalMs);
    return remainingMs / totalMs;
  }

  double get _remainingProgress =>
      _progressFor(widget.remainingDuration, widget.totalDuration);

  bool get _isComplete =>
      widget.totalDuration.inMilliseconds > 0 &&
      widget.remainingDuration.inMilliseconds <= 0;

  void _animateMeltTo(double target) {
    // Start from the currently displayed height to avoid jumps on rebuilds.
    final current = _displayedProgress;
    _meltFrom = current;
    _meltTo = target.clamp(0.0, 1.0);
    if ((_meltFrom - _meltTo).abs() < 0.0005) {
      _meltController.value = 1;
      return;
    }
    // Melt should feel physical: slower when running, quick on restore/reset.
    final distance = (_meltFrom - _meltTo).abs();
    final ms = widget.isRunning
        ? (700 + distance * 900).round()
        : (350 + distance * 500).round();
    _meltController.duration = Duration(milliseconds: ms.clamp(250, 1400));
    _meltController.forward(from: 0);
  }

  double get _displayedProgress {
    final t = Curves.easeInOutCubic.transform(_meltController.value);
    return _meltFrom + (_meltTo - _meltFrom) * t;
  }

  void _syncVisuals({required bool animateMelt}) {
    final shouldFlicker =
        widget.isRunning &&
        !_isComplete &&
        widget.flameStyle != CandleAnimation.off;
    if (shouldFlicker) {
      final lively = widget.flameStyle == CandleAnimation.lively;
      _flickerController.duration = Duration(milliseconds: lively ? 850 : 1700);
      if (!_flickerController.isAnimating) {
        _flickerController.repeat(reverse: true);
      }
    } else {
      if (_flickerController.isAnimating) _flickerController.stop();
      // Keep a stable value for calm paused flame / still mode.
      if (_flickerController.value == 0) _flickerController.value = 0.45;
    }
  }

  Future<void> _onCompleted() async {
    if (_flickerController.isAnimating) _flickerController.stop();
    try {
      await _extinguishController.forward(from: 0);
    } catch (_) {
      // Disposed mid-animation; ignore.
      return;
    }
    if (!mounted || _completionNotified || !_isComplete) return;
    _completionNotified = true;
    widget.onAnimationComplete?.call();
  }

  _FlameVisual get _flameVisual {
    if (_isComplete && _extinguishController.value >= 1) {
      return _FlameVisual.off;
    }
    if (_isComplete) {
      return _FlameVisual.flicker; // extinguishing uses this path
    }
    if (widget.isPaused) {
      // Paused: keep flame visible but calm/stationary.
      return _FlameVisual.calm;
    }
    if (!widget.isRunning) {
      // Idle/reset (full candle, not started): no flame until lit.
      return _FlameVisual.off;
    }
    if (widget.flameStyle == CandleAnimation.off) return _FlameVisual.calm;
    return _FlameVisual.flicker;
  }

  @override
  void dispose() {
    _flickerController.dispose();
    _meltController.dispose();
    _extinguishController.dispose();
    _lightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = CandleVisualTheme.forStyle(widget.themeStyle)
        .forSession(widget.sessionType);

    return Semantics(
      label: 'Candle timer',
      value: '${(100 * _remainingProgress).round()} percent remaining',
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          _flickerController,
          _meltController,
          _extinguishController,
          _lightController,
        ]),
        builder: (context, _) {
          final melt = _displayedProgress;
          final flickerT = _flickerController.isAnimating
              ? _flickerController.value
              : _flickerController.value;
          final visual = _flameVisual;
          final extinguish = _isComplete ? _extinguishController.value : 0.0;
          final light = _lightController.value;

          // Subtle motion values.
          double sway = 0;
          double flameScale = 1;
          double glowBoost = 0;
          if (visual == _FlameVisual.flicker && !_isComplete) {
            final amp = widget.flameStyle == CandleAnimation.lively
                ? 1.0
                : 0.55;
            sway = math.sin(flickerT * math.pi * 2) * 0.055 * amp;
            flameScale =
                1.0 +
                math.sin(flickerT * math.pi * 2) * 0.06 * amp +
                math.cos(flickerT * math.pi * 4) * 0.015 * amp;
            glowBoost = (math.sin(flickerT * math.pi * 2) + 1) * 0.08 * amp;
          } else if (visual == _FlameVisual.calm) {
            sway = 0;
            flameScale = 0.96;
            glowBoost = 0.02;
          } else {
            flameScale = (1.0 - extinguish).clamp(0.0, 1.0);
          }

          // Light-in easing for fresh starts.
          final litAmount = _isComplete ? (1.0 - extinguish) : light;
          if (!_isComplete &&
              widget.isRunning &&
              widget.flameStyle != CandleAnimation.off) {
            glowBoost += (1 - light) * -0.02;
          }

          return SizedBox(
            width: widget.size,
            height: widget.size * 1.28,
            child: CustomPaint(
              painter: _CandlePainter(
                progress: melt,
                theme: baseTheme,
                flameVisual: visual,
                flickerT: flickerT,
                sway: sway,
                flameScale: flameScale,
                glowBoost: glowBoost,
                extinguish: extinguish,
                litAmount: litAmount.clamp(0.0, 1.0),
                isRunning: widget.isRunning,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({
    required this.progress,
    required this.theme,
    required this.flameVisual,
    required this.flickerT,
    required this.sway,
    required this.flameScale,
    required this.glowBoost,
    required this.extinguish,
    required this.litAmount,
    required this.isRunning,
  });

  final double progress;
  final CandleVisualTheme theme;
  final _FlameVisual flameVisual;
  final double flickerT;
  final double sway;
  final double flameScale;
  final double glowBoost;
  final double extinguish;
  final double litAmount;
  final bool isRunning;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;

    // Layout metrics.
    final baseY = h * 0.93;
    final fullTopY = h * 0.24;
    final maxBodyH = baseY - fullTopY;
    final bodyW = w * 0.34;
    final radius = bodyW * 0.26;

    // Height synchronized to remaining time.
    final p = progress.clamp(0.0, 1.0);
    final bodyH = math.max(0.0, maxBodyH * p);
    final topY = baseY - bodyH;
    final left = centerX - bodyW / 2;
    final right = centerX + bodyW / 2;

    _drawAtmosphere(canvas, size, centerX, topY, p);
    _drawTable(canvas, size, centerX, baseY);
    _drawWaxPool(canvas, centerX, baseY, bodyW, p);

    if (bodyH > 1) {
      _drawCandleBody(canvas, left, right, topY, baseY, bodyW, bodyH, radius);
      _drawWaxDrips(canvas, left, right, topY, baseY, bodyW, bodyH, p);
      _drawWick(canvas, centerX, topY, bodyH);
      _drawFlame(canvas, centerX, topY, bodyW);
    } else {
      _drawEmber(canvas, centerX, baseY);
      _drawSmoke(canvas, centerX, baseY - 6);
    }
  }

  void _drawAtmosphere(
    Canvas canvas,
    Size size,
    double cx,
    double topY,
    double p,
  ) {
    final intensity = (0.18 + 0.25 * litAmount + glowBoost) * (p > 0 ? 1 : 0.2);
    final glowCenter = Offset(cx, topY - size.height * 0.05);
    final paint = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              theme.backgroundGlow.withValues(alpha: intensity),
              theme.glow.withValues(alpha: intensity * 0.45),
              Colors.transparent,
            ],
            stops: const <double>[0.0, 0.45, 1.0],
          ).createShader(
            Rect.fromCircle(center: glowCenter, radius: size.width * 0.62),
          );
    canvas.drawCircle(glowCenter, size.width * 0.62, paint);
  }

  void _drawTable(Canvas canvas, Size size, double cx, double baseY) {
    final rect = Rect.fromCenter(
      center: Offset(cx, baseY + size.height * 0.035),
      width: size.width * 0.82,
      height: size.height * 0.09,
    );
    final shadow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          theme.tableShadow.withValues(alpha: 0.55),
          theme.tableShadow.withValues(alpha: 0.18),
          Colors.transparent,
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawOval(rect, shadow);

    // Holder rim.
    final holderRect = Rect.fromCenter(
      center: Offset(cx, baseY + 2),
      width: size.width * 0.56,
      height: size.height * 0.055,
    );
    canvas.drawOval(
      holderRect,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[
            Color(0xFF8A7662),
            Color(0xFF4E3F33),
            Color(0xFFB89C82),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(holderRect),
    );
    canvas.drawOval(
      holderRect.deflate(6),
      Paint()..color = const Color(0xFF3A2E26),
    );
  }

  void _drawWaxPool(
    Canvas canvas,
    double cx,
    double baseY,
    double bodyW,
    double p,
  ) {
    // Melted wax accumulates as the candle shrinks.
    final melted = (1 - p).clamp(0.0, 1.0);
    if (melted <= 0.01) return;
    final poolW = bodyW * (0.95 + melted * 0.75);
    final poolH = bodyW * (0.16 + melted * 0.10);
    final rect = Rect.fromCenter(
      center: Offset(cx, baseY - 2),
      width: poolW,
      height: poolH,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            theme.pool.withValues(alpha: 0.95),
            theme.waxShadow.withValues(alpha: 0.9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    // Highlight on pooled wax.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - poolW * 0.15, baseY - poolH * 0.15),
        width: poolW * 0.45,
        height: poolH * 0.35,
      ),
      Paint()..color = theme.waxHighlight.withValues(alpha: 0.25),
    );
  }

  void _drawCandleBody(
    Canvas canvas,
    double left,
    double right,
    double topY,
    double baseY,
    double bodyW,
    double bodyH,
    double radius,
  ) {
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, topY, right, baseY),
      Radius.circular(radius),
    );

    // Body gradient (wax texture base).
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          theme.waxHighlight,
          theme.waxTop,
          theme.waxMid,
          theme.waxShadow,
        ],
        stops: const <double>[0.0, 0.18, 0.55, 1.0],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTRB(left, topY, right, baseY));
    canvas.drawRRect(bodyRect, bodyPaint);

    // Subtle vertical wax streaks for realism.
    final streakPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = theme.waxHighlight.withValues(alpha: 0.18);
    for (final dx in <double>[-0.22, -0.05, 0.12, 0.28]) {
      final x = left + bodyW * (0.5 + dx);
      canvas.drawLine(
        Offset(x, topY + radius),
        Offset(x, baseY - 4),
        streakPaint,
      );
    }
    final shadowStreak = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = theme.waxShadow.withValues(alpha: 0.18);
    for (final dx in <double>[-0.32, 0.34]) {
      final x = left + bodyW * (0.5 + dx);
      canvas.drawLine(
        Offset(x, topY + radius + 6),
        Offset(x, baseY - 6),
        shadowStreak,
      );
    }

    // Soft inner shadow near edges.
    canvas.drawRRect(
      bodyRect.deflate(1.2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.black.withValues(alpha: 0.08),
    );

    // Top rim / melted wax lip.
    final rimRect = Rect.fromCenter(
      center: Offset((left + right) / 2, topY + 2),
      width: bodyW - 2,
      height: radius * 1.15,
    );
    canvas.drawOval(
      rimRect,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[theme.waxHighlight, theme.waxMid, theme.waxShadow],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rimRect),
    );

    // Wax pool on top surface.
    final poolRect = Rect.fromCenter(
      center: Offset((left + right) / 2, topY + 3),
      width: bodyW * 0.72,
      height: radius * 0.62,
    );
    canvas.drawOval(
      poolRect,
      Paint()..color = theme.pool.withValues(alpha: 0.75),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset((left + right) / 2 - bodyW * 0.12, topY + 1),
        width: bodyW * 0.28,
        height: radius * 0.22,
      ),
      Paint()..color = theme.waxHighlight.withValues(alpha: 0.55),
    );
  }

  void _drawWaxDrips(
    Canvas canvas,
    double left,
    double right,
    double topY,
    double baseY,
    double bodyW,
    double bodyH,
    double p,
  ) {
    final melted = (1 - p).clamp(0.0, 1.0);
    // A few fixed drips that "grow" as melting progresses.
    final drips = <_Drip>[
      _Drip(x: left + bodyW * 0.18, start: 0.08, length: 0.34, width: 0.085),
      _Drip(x: left + bodyW * 0.74, start: 0.16, length: 0.26, width: 0.075),
      _Drip(x: left + bodyW * 0.56, start: 0.38, length: 0.18, width: 0.065),
    ];

    for (final drip in drips) {
      final visible = ((melted - drip.start) / 0.25).clamp(0.0, 1.0);
      if (visible <= 0) continue;
      final dripLen = bodyH * drip.length * visible;
      final dripW = bodyW * drip.width;
      final top = topY + bodyH * 0.06;
      final bottom = math.min(top + dripLen, baseY - 4);
      if (bottom <= top + 6) continue;

      final path = Path()
        ..moveTo(drip.x - dripW / 2, top)
        ..quadraticBezierTo(
          drip.x - dripW / 2,
          (top + bottom) / 2,
          drip.x - dripW * 0.15,
          bottom - dripW * 0.35,
        )
        ..quadraticBezierTo(
          drip.x,
          bottom,
          drip.x + dripW * 0.15,
          bottom - dripW * 0.35,
        )
        ..quadraticBezierTo(
          drip.x + dripW / 2,
          (top + bottom) / 2,
          drip.x + dripW / 2,
          top,
        )
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader =
              LinearGradient(
                colors: <Color>[
                  theme.waxHighlight.withValues(alpha: 0.9),
                  theme.drip,
                  theme.waxShadow.withValues(alpha: 0.8),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ).createShader(
                Rect.fromLTRB(drip.x - dripW, top, drip.x + dripW, bottom),
              ),
      );
      // Highlight.
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = theme.waxHighlight.withValues(alpha: 0.35),
      );
    }

    // Soft rim overflow near top edge.
    final rimDrip = Paint()
      ..color = theme.drip.withValues(alpha: 0.45 * melted);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(right - bodyW * 0.2, topY + bodyH * 0.05),
        width: bodyW * 0.18,
        height: bodyW * 0.08,
      ),
      rimDrip,
    );
  }

  void _drawWick(Canvas canvas, double cx, double topY, double bodyH) {
    final wickH = (bodyH * 0.08).clamp(8.0, 18.0);
    final wickTop = topY - wickH + 2;
    final wickBottom = topY + 4;
    final paint = Paint()
      ..color = theme.wick
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, wickTop), Offset(cx, wickBottom), paint);
    // Slight curl at the tip.
    final tipPaint = Paint()
      ..color = theme.wick.withValues(alpha: 0.8)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx + 1.2, wickTop + 1.5), radius: 2.0),
      -math.pi / 2,
      math.pi * 0.8,
      false,
      tipPaint,
    );
  }

  void _drawFlame(Canvas canvas, double cx, double topY, double bodyW) {
    if (flameVisual == _FlameVisual.off) {
      _drawSmoke(canvas, cx, topY - 8);
      return;
    }

    final wickTop = topY - (bodyW * 0.12).clamp(8.0, 16.0);
    final flameH = bodyW * 0.62 * flameScale * (0.65 + litAmount * 0.35);
    final flameW = bodyW * 0.22 * flameScale;
    final lean = sway * bodyW * 0.25;

    // Extinguish: shrink and lift into smoke.
    final extinguishScale = (1.0 - extinguish).clamp(0.0, 1.0);
    final lift = extinguish * 10;
    final tip = Offset(
      cx + lean * 1.4,
      wickTop - flameH * extinguishScale - lift,
    );
    final base = Offset(cx, wickTop + 2);
    final leftCtrl = Offset(cx - flameW * 1.1, wickTop - flameH * 0.45);
    final rightCtrl = Offset(cx + flameW * 1.1, wickTop - flameH * 0.45);

    // Glow behind flame.
    if (extinguishScale > 0.05) {
      final glowCenter = Offset(cx + lean * 0.6, wickTop - flameH * 0.35);
      final glowPaint = Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                theme.glow.withValues(
                  alpha: (0.38 + glowBoost) * extinguishScale,
                ),
                theme.flameOuter.withValues(
                  alpha: (0.14 + glowBoost * 0.4) * extinguishScale,
                ),
                Colors.transparent,
              ],
              stops: const <double>[0.0, 0.45, 1.0],
            ).createShader(
              Rect.fromCircle(center: glowCenter, radius: bodyW * 0.85),
            );
      canvas.drawCircle(glowCenter, bodyW * 0.85, glowPaint);
    }

    if (extinguishScale <= 0.05) {
      _drawSmoke(canvas, cx, wickTop - 6, strength: extinguish);
      return;
    }

    // Outer flame.
    final outer = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        rightCtrl.dx + lean * 0.3,
        rightCtrl.dy,
        cx + flameW * 0.9,
        wickTop - flameH * 0.05,
        base.dx,
        base.dy,
      )
      ..cubicTo(
        cx - flameW * 0.9,
        wickTop - flameH * 0.05,
        leftCtrl.dx + lean * 0.3,
        leftCtrl.dy,
        tip.dx,
        tip.dy,
      );
    canvas.drawPath(
      outer,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: <Color>[
                theme.flameOuter,
                theme.flameMid,
                theme.flameMid.withValues(alpha: 0.95),
              ],
              stops: const <double>[0.0, 0.55, 1.0],
            ).createShader(
              Rect.fromLTRB(cx - flameW, tip.dy, cx + flameW, base.dy),
            ),
    );

    // Inner core.
    final coreTip = Offset(cx + lean * 0.8, wickTop - flameH * 0.52);
    final coreBase = Offset(cx, wickTop + 1);
    final coreW = flameW * 0.52;
    final core = Path()
      ..moveTo(coreTip.dx, coreTip.dy)
      ..cubicTo(
        cx + coreW,
        wickTop - flameH * 0.28,
        cx + coreW * 0.85,
        wickTop - 2,
        coreBase.dx,
        coreBase.dy,
      )
      ..cubicTo(
        cx - coreW * 0.85,
        wickTop - 2,
        cx - coreW,
        wickTop - flameH * 0.28,
        coreTip.dx,
        coreTip.dy,
      );
    canvas.drawPath(
      core,
      Paint()..color = theme.flameCore.withValues(alpha: 0.95),
    );

    // Blue base near wick.
    final blueBase = Path()
      ..moveTo(cx, wickTop - flameH * 0.10)
      ..quadraticBezierTo(cx + flameW * 0.35, wickTop - 2, cx, base.dy)
      ..quadraticBezierTo(
        cx - flameW * 0.35,
        wickTop - 2,
        cx,
        wickTop - flameH * 0.10,
      );
    canvas.drawPath(
      blueBase,
      Paint()
        ..color = const Color(0xFF6AA7D8)
            .withValues(alpha: 0.35 * extinguishScale),
    );

    // Smoke wisps during extinguish.
    if (extinguish > 0.15) {
      _drawSmoke(canvas, cx, tip.dy - 4, strength: extinguish);
    }
  }

  void _drawSmoke(Canvas canvas, double cx, double y, {double strength = 1.0}) {
    final alpha = (0.10 + strength * 0.18).clamp(0.0, 0.35);
    final paint = Paint()
      ..color = const Color(0xFFB8B0A6).withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final dx = (i - 1) * 5.0;
      final path = Path()
        ..moveTo(cx + dx, y)
        ..quadraticBezierTo(
          cx + dx + 6,
          y - 10 - i * 6,
          cx + dx - 2,
          y - 22 - i * 8,
        );
      canvas.drawPath(path, paint);
    }
  }

  void _drawEmber(Canvas canvas, double cx, double baseY) {
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              const Color(0xFFFFA050).withValues(alpha: 0.35),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, baseY - 8), radius: 10),
          );
    canvas.drawCircle(Offset(cx, baseY - 8), 10, glow);
  }

  @override
  bool shouldRepaint(covariant _CandlePainter old) {
    return old.progress != progress ||
        old.theme != theme ||
        old.flameVisual != flameVisual ||
        old.flickerT != flickerT ||
        old.sway != sway ||
        old.flameScale != flameScale ||
        old.glowBoost != glowBoost ||
        old.extinguish != extinguish ||
        old.litAmount != litAmount ||
        old.isRunning != isRunning;
  }
}

class _Drip {
  const _Drip({
    required this.x,
    required this.start,
    required this.length,
    required this.width,
  });
  final double x;
  final double start;
  final double length;
  final double width;
}
