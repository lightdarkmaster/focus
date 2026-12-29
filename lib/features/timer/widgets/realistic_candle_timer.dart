import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/candle_theme.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/candle_painter.dart';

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
    this.themeStyle = CandleThemeStyle.classic,
    this.flameStyle = CandleAnimation.gentle,
    this.sessionType = SessionType.focus,
    this.size = 280,
    this.preview = false,
  });

  /// Remaining time. The candle height is derived from this value.
  final Duration remainingDuration;

  /// Total configured session duration.
  final Duration totalDuration;

  /// Whether the timer is actively running (melting/flickering).
  final bool isRunning;

  /// Whether the session is paused (melting stops, flame keeps flickering).
  final bool isPaused;

  /// Called after the extinguish animation finishes when the candle is spent.
  final VoidCallback? onAnimationComplete;

  final CandleThemeStyle themeStyle;
  final CandleAnimation flameStyle;
  final SessionType sessionType;
  final double size;

  /// Static lit thumbnail mode used by the settings theme picker.
  final bool preview;

  @override
  State<RealisticCandleTimer> createState() => _RealisticCandleTimerState();
}

class _RealisticCandleTimerState extends State<RealisticCandleTimer>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _flickerController;
  late final AnimationController _meltController;
  late final AnimationController _extinguishController;
  late final AnimationController _lightController;
  late final AnimationController _smokeController;

  double _meltFrom = 1;
  double _meltTo = 1;
  bool _wasComplete = false;
  bool _completionNotified = false;
  bool _completionCallbackSent = false;
  bool _smokeArmed = false;
  bool _visible = true;
  bool _appActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _flickerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
      value: 0.45,
    );
    _meltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1,
    );
    _extinguishController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      value: 1,
    );
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      value: 1,
    );
    _smokeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
      value: 1,
    );
    _extinguishController.addStatusListener(_onExtinguishStatus);
    _smokeController.addStatusListener(_onSmokeStatus);

    final initial = _remainingProgress;
    _meltFrom = initial;
    _meltTo = initial;
    _meltController.value = 1;
    _wasComplete = _isComplete;
    if (_isComplete) {
      _extinguishController.value = 1;
      _smokeController.value = 1;
      _completionNotified = true;
      _completionCallbackSent = true;
    }
    if (widget.preview) {
      _flickerController.value = 0.42;
      _lightController.value = 1;
      _smokeController.value = 1;
    } else {
      _syncVisuals();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible != _visible) {
      _visible = visible;
      if (!_shouldAnimate) {
        _stopAnimations();
      } else {
        _resumeAnimations();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (active != _appActive) {
      _appActive = active;
      if (!_shouldAnimate) {
        _stopAnimations();
      } else {
        _resumeAnimations();
      }
    }
  }

  bool get _shouldAnimate => mounted && _visible && _appActive;

  void _stopAnimations() {
    _flickerController.stop();
    _meltController.stop();
    _extinguishController.stop();
    _lightController.stop();
    _smokeController.stop();
  }

  void _resumeAnimations() {
    if (!_shouldAnimate || widget.preview) return;
    if ((_meltFrom - _meltTo).abs() > 0.0005 && _meltController.value < 1) {
      _meltController.forward(from: _meltController.value);
    }
    if (!_isComplete &&
        (widget.isRunning || widget.isPaused) &&
        _lightController.value < 1) {
      _lightController.forward(from: _lightController.value);
    }
    if (_isComplete && !_completionCallbackSent) {
      if (_extinguishController.value < 1) {
        _extinguishController.forward(from: _extinguishController.value);
      } else {
        _notifyCompletion();
      }
    }
    if (_smokeArmed && _smokeController.value < 1) {
      _smokeController.forward(from: _smokeController.value);
    }
    _syncVisuals();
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
    final pauseBegan = widget.isPaused && !oldWidget.isPaused;
    final runningChanged = oldWidget.isRunning != widget.isRunning;
    final pausedChanged = oldWidget.isPaused != widget.isPaused;
    final oldLit =
        oldWidget.isRunning || oldWidget.isPaused || oldWidget.preview;
    final newLit = widget.isRunning || widget.isPaused || widget.preview;
    final nowComplete = _isComplete;

    if (pauseBegan) {
      // Freeze melting exactly where it is; the flame keeps flickering.
      final displayed = _displayedProgress;
      _meltFrom = displayed;
      _meltTo = displayed;
      _meltController.value = 1;
      _meltController.stop();
    } else if (progressChanged || durationChanged) {
      _animateMeltTo(newProgress);
    }

    if (nowComplete && !_wasComplete) {
      _wasComplete = true;
      _completionNotified = false;
      _completionCallbackSent = false;
      if (!widget.preview) _beginExtinguishAndSmoke();
    } else if (!nowComplete && _wasComplete) {
      _wasComplete = false;
      _completionNotified = false;
      _completionCallbackSent = false;
      _extinguishController.value = 1;
      _extinguishController.stop();
      _smokeController.value = 1;
      _smokeController.stop();
      _smokeArmed = false;
    }

    if (!oldLit &&
        newLit &&
        newProgress > 0.95 &&
        !_wasComplete &&
        !widget.preview) {
      _lightController.forward(from: 0);
      _extinguishController.value = 1;
      _extinguishController.stop();
      _smokeController.value = 1;
      _smokeController.stop();
      _smokeArmed = false;
      _completionNotified = false;
      _completionCallbackSent = false;
    }

    final oldActive =
        oldWidget.isRunning || oldWidget.isPaused || oldWidget.preview;
    final newActive = widget.isRunning || widget.isPaused;
    if (oldActive && !newActive && !nowComplete && !widget.preview) {
      _beginResetSmoke();
    }

    if (runningChanged ||
        pausedChanged ||
        oldWidget.flameStyle != widget.flameStyle ||
        oldWidget.themeStyle != widget.themeStyle ||
        oldWidget.sessionType != widget.sessionType ||
        oldWidget.preview != widget.preview ||
        progressChanged ||
        durationChanged) {
      _syncVisuals();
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
    final current = _displayedProgress;
    _meltFrom = current;
    _meltTo = target.clamp(0.0, 1.0);
    if ((_meltFrom - _meltTo).abs() < 0.0005) {
      _meltController.value = 1;
      return;
    }
    final distance = (_meltFrom - _meltTo).abs();
    final ms = widget.isRunning
        ? (700 + distance * 900).round()
        : (350 + distance * 500).round();
    _meltController.duration = Duration(milliseconds: ms.clamp(250, 1400));
    if (_shouldAnimate && !widget.preview) {
      _meltController.forward(from: 0);
    } else {
      _meltController.value = 1;
    }
  }

  double get _displayedProgress {
    final t = Curves.easeInOutCubic.transform(_meltController.value);
    return _meltFrom + (_meltTo - _meltFrom) * t;
  }

  void _syncVisuals() {
    if (widget.preview) return;
    final shouldFlicker =
        _shouldAnimate &&
        ((widget.isRunning && !_isComplete) || widget.isPaused) &&
        widget.flameStyle != CandleAnimation.off;
    if (shouldFlicker) {
      final lively = widget.flameStyle == CandleAnimation.lively;
      _flickerController.duration = Duration(
        milliseconds: lively ? 1300 : 2300,
      );
      if (!_flickerController.isAnimating) {
        _flickerController.repeat(reverse: true);
      }
    } else {
      if (_flickerController.isAnimating) _flickerController.stop();
      if (_flickerController.value == 0) _flickerController.value = 0.45;
    }
  }

  void _beginExtinguishAndSmoke() {
    _extinguishController.value = 0;
    _smokeController.value = 0;
    _smokeArmed = true;
    if (_shouldAnimate && !widget.preview) {
      _extinguishController.forward(from: 0);
      _smokeController.forward(from: 0);
    }
  }

  void _beginResetSmoke() {
    _extinguishController.value = 1;
    _extinguishController.stop();
    _completionNotified = false;
    _completionCallbackSent = false;
    _smokeController.value = 0;
    _smokeArmed = true;
    if (_shouldAnimate && !widget.preview) {
      _smokeController.forward(from: 0);
    }
  }

  void _onExtinguishStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _notifyCompletion();
    }
  }

  void _onSmokeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _smokeArmed = false;
    }
  }

  void _notifyCompletion() {
    if (!mounted || _completionNotified || !_isComplete) return;
    _completionNotified = true;
    if (_completionCallbackSent) return;
    _completionCallbackSent = true;
    widget.onAnimationComplete?.call();
  }

  CandleFlameVisual get _flameVisual {
    if (widget.preview) {
      return widget.flameStyle == CandleAnimation.off
          ? CandleFlameVisual.calm
          : CandleFlameVisual.flicker;
    }
    if (_isComplete) {
      return _extinguishController.value >= 1
          ? CandleFlameVisual.off
          : CandleFlameVisual.flicker;
    }
    if (widget.isPaused) {
      return widget.flameStyle == CandleAnimation.off
          ? CandleFlameVisual.calm
          : CandleFlameVisual.flicker;
    }
    if (widget.isRunning) {
      return widget.flameStyle == CandleAnimation.off
          ? CandleFlameVisual.calm
          : CandleFlameVisual.flicker;
    }
    return CandleFlameVisual.off;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _extinguishController.removeStatusListener(_onExtinguishStatus);
    _smokeController.removeStatusListener(_onSmokeStatus);
    _flickerController.dispose();
    _meltController.dispose();
    _extinguishController.dispose();
    _lightController.dispose();
    _smokeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CandleTheme.forStyle(widget.themeStyle)
        .forSession(widget.sessionType);

    return Semantics(
      label: 'Candle timer',
      value: '${(100 * _remainingProgress).round()} percent remaining',
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size * 1.28,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Static holder and table shadow (cached).
              RepaintBoundary(
                child: CustomPaint(
                  painter: CandleBackdropPainter(theme: theme),
                  isComplex: true,
                  willChange: false,
                ),
              ),
              // Moving wax, flame, drips and smoke repaint inside this boundary.
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: Listenable.merge(<Listenable>[
                    _flickerController,
                    _meltController,
                    _extinguishController,
                    _lightController,
                    _smokeController,
                  ]),
                  builder: (context, _) {
                    final melt = widget.preview
                        ? _remainingProgress
                        : _displayedProgress;
                    final isComplete = _isComplete;
                    final preview = widget.preview;
                    final visual = _flameVisual;
                    final extinguish = isComplete
                        ? _extinguishController.value.clamp(0.0, 1.0)
                        : 0.0;
                    final flickerT = preview ? 0.42 : _flickerController.value;
                    final light = preview ? 1.0 : _lightController.value;
                    final activeLit =
                        preview || widget.isRunning || widget.isPaused;
                    final litAmount = preview
                        ? 1.0
                        : (isComplete
                              ? (1 - extinguish).clamp(0.0, 1.0)
                              : (activeLit ? light : 0.0));

                    double sway = 0;
                    double flameScale = 1;
                    double glowBoost = 0;
                    if (visual == CandleFlameVisual.flicker) {
                      final amp = widget.flameStyle == CandleAnimation.lively
                          ? 1.0
                          : (widget.isPaused ? 0.65 : 0.55);
                      final fade = isComplete ? (1 - extinguish) : 1.0;
                      sway = math.sin(flickerT * math.pi * 2) * 0.05 * amp;
                      flameScale =
                          fade *
                          (1.0 +
                              math.sin(flickerT * math.pi * 2) * 0.05 * amp +
                              math.cos(flickerT * math.pi * 4) * 0.02 * amp);
                      glowBoost =
                          (math.sin(flickerT * math.pi * 2 + 0.5) + 1) *
                          0.05 *
                          amp *
                          fade;
                    } else if (visual == CandleFlameVisual.calm) {
                      flameScale = 0.96;
                      glowBoost = 0.02;
                    } else {
                      flameScale = 0;
                    }

                    return CustomPaint(
                      painter: CandleDynamicPainter(
                        theme: theme,
                        progress: melt,
                        flameVisual: visual,
                        flickerT: flickerT,
                        sway: sway,
                        flameScale: flameScale,
                        glowBoost: glowBoost,
                        extinguish: extinguish,
                        litAmount: litAmount.clamp(0.0, 1.0),
                        smokeT: _smokeController.value,
                        isRunning: widget.isRunning,
                        isPaused: widget.isPaused,
                      ),
                      isComplex: true,
                      willChange: true,
                    );
                  },
                ),
              ),
              // Static glass/rims in front of the candle (cached).
              RepaintBoundary(
                child: CustomPaint(
                  painter: CandleFrontPainter(theme: theme),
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
