import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/features/settings/domain/app_settings.dart';

/// Candle-inspired animated flame. Animation preferences are respected and
/// the controller is always disposed with the widget.
class CandleFlame extends StatefulWidget {
  const CandleFlame({
    super.key,
    this.size = 56,
    this.isLit = true,
    this.style = CandleAnimation.gentle,
  });

  final double size;
  final bool isLit;
  final CandleAnimation style;

  @override
  State<CandleFlame> createState() => _CandleFlameState();
}

class _CandleFlameState extends State<CandleFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant CandleFlame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style || oldWidget.isLit != widget.isLit) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.style == CandleAnimation.off || !widget.isLit) {
      _controller.stop();
      _controller.reset();
      return;
    }
    _controller.duration = widget.style == CandleAnimation.lively
        ? const Duration(milliseconds: 900)
        : const Duration(milliseconds: 1800);
    if (!_controller.isAnimating) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final lit = widget.isLit;
    final sway = widget.style == CandleAnimation.lively ? 0.055 : 0.03;
    final scale = widget.style == CandleAnimation.lively ? 0.12 : 0.06;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final flicker = lit && widget.style != CandleAnimation.off
            ? 1.0 + (t - 0.5) * 2 * scale
            : 1.0;
        final rotation = lit && widget.style != CandleAnimation.off
            ? (t - 0.5) * 2 * sway
            : 0.0;
        final opacity = lit ? 1.0 : 0.25;

        return Transform.rotate(
          angle: rotation,
          child: Transform.scale(
            scale: flicker,
            child: Opacity(
              opacity: opacity,
              child: SizedBox(
                width: size,
                height: size * 1.45,
                child: CustomPaint(
                  painter: _FlamePainter(glowBoost: lit ? t : 0),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FlamePainter extends CustomPainter {
  _FlamePainter({required this.glowBoost});

  final double glowBoost;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final baseY = size.height * 0.92;
    final topY = size.height * 0.06;
    final width = size.width * 0.42;

    // Soft ambient glow.
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              AppColors.flameMid.withValues(alpha: 0.35 + glowBoost * 0.12),
              AppColors.flameOuter.withValues(alpha: 0.10),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(centerX, size.height * 0.55),
              radius: size.width * 0.78,
            ),
          );
    canvas.drawCircle(
      Offset(centerX, size.height * 0.55),
      size.width * 0.78,
      glow,
    );

    // Outer flame.
    final outer = Path()
      ..moveTo(centerX, topY)
      ..cubicTo(
        centerX + width * 0.95,
        size.height * 0.34,
        centerX + width * 1.12,
        size.height * 0.72,
        centerX,
        baseY,
      )
      ..cubicTo(
        centerX - width * 1.12,
        size.height * 0.72,
        centerX - width * 0.95,
        size.height * 0.34,
        centerX,
        topY,
      );
    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[AppColors.flameOuter, AppColors.flameMid],
        ).createShader(Rect.fromLTWH(0, topY, size.width, baseY - topY)),
    );

    // Inner bright core.
    final inner = Path()
      ..moveTo(centerX, size.height * 0.36)
      ..cubicTo(
        centerX + width * 0.52,
        size.height * 0.52,
        centerX + width * 0.62,
        size.height * 0.78,
        centerX,
        baseY * 0.97,
      )
      ..cubicTo(
        centerX - width * 0.62,
        size.height * 0.78,
        centerX - width * 0.52,
        size.height * 0.52,
        centerX,
        size.height * 0.36,
      );
    canvas.drawPath(inner, Paint()..color = AppColors.flameCore);
  }

  @override
  bool shouldRepaint(covariant _FlamePainter oldDelegate) =>
      oldDelegate.glowBoost != glowBoost;
}
