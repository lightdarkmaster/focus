import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';

/// Reusable settings row supporting switches, values, and navigation.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
    this.trailing,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final Widget? trailing;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final valueMaxWidth = constraints.maxWidth * 0.42;
        return Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            if (switchValue != null)
              Switch(value: switchValue!, onChanged: onSwitchChanged)
            else if (trailing != null)
              trailing!
            else if (value != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: valueMaxWidth),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (onTap != null) ...<Widget>[
                      const SizedBox(width: 6),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ],
                  ],
                ),
              )
            else if (onTap != null)
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: theme.textTheme.bodySmall?.color,
              ),
          ],
        );
      },
    );

    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: content,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (onTap != null)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: padded,
          )
        else
          padded,
        if (!isLast)
          Padding(
            padding: const EdgeInsets.only(left: 66),
            child: Divider(
              height: 1,
              thickness: 1,
              color: palette.border.withValues(alpha: 0.55),
            ),
          ),
      ],
    );
  }
}
