import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';

/// Design tokens for the glassmorphism system.
class GlassTokens {
  GlassTokens._();

  static const double radiusLg = 24;
  static const double radiusMd = 18;
  static const double radiusSm = 14;
  static const double blurStrong = 18;
  static const double blurMedium = 12;
  static const double blurLight = 8;

  static double surfaceOpacity(
    BuildContext context, {
    double dark = 0.10,
    double light = 0.55,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? dark : light;
  }

  static Color borderColor(
    BuildContext context, {
    double dark = 0.14,
    double light = 0.45,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? Colors.white.withValues(alpha: dark)
        : Colors.white.withValues(alpha: light);
  }

  static Color highlightColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Colors.white.withValues(alpha: isDark ? 0.10 : 0.65);
  }

  static Color fillColor(BuildContext context, {double? opacity, Color? tint}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? (isDark ? const Color(0xFF2A2623) : Colors.white);
    final o = opacity ?? (isDark ? 0.42 : 0.58);
    return base.withValues(alpha: o);
  }

  static List<BoxShadow> shadows(
    BuildContext context, {
    bool glow = false,
    Color? glowColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shadow = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : const Color(0xFF4A3A28).withValues(alpha: 0.10);
    return <BoxShadow>[
      BoxShadow(
        color: shadow,
        blurRadius: isDark ? 24 : 20,
        offset: const Offset(0, 10),
        spreadRadius: -2,
      ),
      if (glow)
        BoxShadow(
          color: (glowColor ?? Theme.of(context).colorScheme.primary)
              .withValues(alpha: isDark ? 0.18 : 0.12),
          blurRadius: 28,
          spreadRadius: 0,
          offset: const Offset(0, 6),
        ),
    ];
  }
}

/// A frosted-glass surface with blur, translucent fill, border and shadow.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = GlassTokens.radiusMd,
    this.blur = 0,
    this.opacity,
    this.color,
    this.borderColor,
    this.showBorder = true,
    this.showShadow = true,
    this.glow = false,
    this.glowColor,
    this.gradient,
    this.clip = true,
    this.showHighlight = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final double? opacity;
  final Color? color;
  final Color? borderColor;
  final bool showBorder;
  final bool showShadow;
  final bool glow;
  final Color? glowColor;
  final Gradient? gradient;
  final bool clip;
  final bool showHighlight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = GlassTokens.fillColor(context, opacity: opacity, tint: color);
    final border =
        borderColor ??
        GlassTokens.borderColor(context, dark: 0.10, light: 0.38);
    final radius = BorderRadius.circular(borderRadius);

    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: gradient == null ? fill : null,
        gradient:
            gradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                fill.withValues(
                  alpha: (fill.a + (isDark ? 0.04 : 0.08)).clamp(0.0, 1.0),
                ),
                fill.withValues(
                  alpha: (fill.a * (isDark ? 0.86 : 0.94)).clamp(0.0, 1.0),
                ),
              ],
            ),
        border: showBorder ? Border.all(color: border, width: 1) : null,
        boxShadow: showShadow
            ? GlassTokens.shadows(context, glow: glow, glowColor: glowColor)
            : null,
      ),
      child: showHighlight
          ? Stack(
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 12,
                  right: 12,
                  child: IgnorePointer(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.0),
                            GlassTokens.highlightColor(context)
                                .withValues(alpha: isDark ? 0.08 : 0.35),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            )
          : child,
    );

    Widget content = surface;
    if (blur > 0) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: surface,
        ),
      );
    } else if (clip) {
      content = ClipRRect(borderRadius: radius, child: surface);
    }

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }
    return content;
  }
}

/// Interactive glass surface with press feedback.
class GlassPressable extends StatefulWidget {
  const GlassPressable({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = GlassTokens.radiusMd,
    this.padding,
    this.blur = GlassTokens.blurLight,
    this.opacity,
    this.color,
    this.borderColor,
    this.glow = false,
    this.glowColor,
    this.showShadow = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double? opacity;
  final Color? color;
  final Color? borderColor;
  final bool glow;
  final Color? glowColor;
  final bool showShadow;

  @override
  State<GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<GlassPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        scale: _pressed ? 0.985 : 1.0,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 140),
          opacity: _pressed ? 0.92 : 1.0,
          child: GlassPanel(
            padding: widget.padding,
            borderRadius: widget.borderRadius,
            blur: widget.blur,
            opacity: widget.opacity,
            color: widget.color,
            borderColor: widget.borderColor,
            glow: widget.glow,
            glowColor: widget.glowColor,
            showShadow: widget.showShadow,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Glass-styled icon button.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 42,
    this.iconSize = 20,
    this.color,
    this.glow = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? color;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = color ?? theme.colorScheme.onSurface;
    final btn = GlassPressable(
      onTap: onPressed,
      borderRadius: size / 2,
      blur: 10,
      glow: glow,
      glowColor: theme.colorScheme.primary,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

/// A warm ambient background gradient used behind glass surfaces.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final primary = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? <Color>[
                  bg,
                  const Color(0xFF1A1715),
                  Color.lerp(bg, primary, 0.06)!,
                ]
              : <Color>[
                  bg,
                  const Color(0xFFF6EFE4),
                  Color.lerp(bg, primary, 0.08)!,
                ],
          stops: const <double>[0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: <Widget>[
          // Ambient glow top-right
          Positioned(
            top: -80,
            right: -40,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      primary.withValues(alpha: isDark ? 0.18 : 0.12),
                      primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Ambient glow bottom-left
          Positioned(
            bottom: 120,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppColors.flameOuter.withValues(
                        alpha: isDark ? 0.10 : 0.08,
                      ),
                      AppColors.flameOuter.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
