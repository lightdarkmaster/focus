import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';

/// Rounded, softly elevated surface used across all screens.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    this.shadow = true,
    this.borderRadius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final bool shadow;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final surface = color ?? Theme.of(context).colorScheme.surface;

    final decoration = BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor ?? palette.border, width: 1),
      boxShadow: shadow
          ? <BoxShadow>[
              BoxShadow(
                color: palette.shadow,
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          decoration: decoration,
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
