import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/shared/widgets/glass.dart';

/// Rounded glass surface used across all screens.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    this.shadow = true,
    this.borderRadius = 20,
    this.glass = true,
    this.blur,
    this.glow = false,
    this.glowColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final bool shadow;
  final double borderRadius;
  final bool glass;
  final double? blur;
  final bool glow;
  final Color? glowColor;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    if (!widget.glass) {
      final decoration = BoxDecoration(
        color: widget.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: widget.borderColor ?? palette.border,
          width: 1,
        ),
        boxShadow: widget.shadow
            ? <BoxShadow>[
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      );
      final body = Container(
        decoration: decoration,
        padding: widget.padding,
        child: widget.child,
      );
      if (widget.onTap == null) return body;
      return Material(
        color: Colors.transparent,
        child: InkWell(onTap: widget.onTap, borderRadius: radius, child: body),
      );
    }

    final fill = GlassTokens.fillColor(
      context,
      opacity: isDark ? 0.34 : 0.52,
      tint: widget.color,
    );
    final border =
        widget.borderColor ??
        GlassTokens.borderColor(context, dark: 0.10, light: 0.38);

    Widget surface = Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            fill.withValues(
              alpha: (fill.a + (isDark ? 0.05 : 0.08)).clamp(0.0, 1.0),
            ),
            fill.withValues(
              alpha: (fill.a * (isDark ? 0.90 : 0.96)).clamp(0.0, 1.0),
            ),
          ],
        ),
        border: Border.all(color: border, width: 1),
        boxShadow: widget.shadow
            ? GlassTokens.shadows(
                context,
                glow: widget.glow,
                glowColor: widget.glowColor,
              )
            : null,
      ),
      child: widget.child,
    );

    // Apply blur only when explicitly requested (e.g. overlays). On solid backgrounds
    // blur adds cost without visual benefit and can create edge artifacts.
    final blurSigma = widget.blur ?? 0.0;
    if (blurSigma > 0) {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: surface,
        ),
      );
    } else {
      surface = ClipRRect(borderRadius: radius, child: surface);
    }

    if (widget.onTap == null) return surface;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        scale: _pressed ? 0.985 : 1.0,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 140),
          opacity: _pressed ? 0.96 : 1.0,
          child: surface,
        ),
      ),
    );
  }
}
