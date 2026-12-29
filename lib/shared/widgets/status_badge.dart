import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final SessionStatus status;

  Color _color(AppPalette palette, ColorScheme scheme) {
    switch (status) {
      case SessionStatus.completed:
        return palette.success;
      case SessionStatus.interrupted:
        return AppColors.darkPrimary;
      case SessionStatus.cancelled:
        return palette.error;
      case SessionStatus.running:
      case SessionStatus.paused:
        return scheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final color = _color(palette, Theme.of(context).colorScheme);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
