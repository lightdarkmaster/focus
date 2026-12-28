import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

class GreetingHeader extends ConsumerWidget {
  const GreetingHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final totals = ref.watch(dailyTotalsProvider).value;
    final goal = ref.watch(appSettingsProvider).dailyFocusGoalSeconds;
    final percent = totals == null
        ? 0.0
        : DurationUtilsX.percentage(totals.today, goal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          DateUtilsX.formatReadableDate(now),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          DateUtilsX.greeting(now),
          style: theme.textTheme.displayMedium,
        ),
        const SizedBox(height: 4),
        Text(
          AppConstants.motivationalMessages[now.day %
              AppConstants.motivationalMessages.length],
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'Daily focus',
                        style: theme.textTheme.labelMedium,
                      ),
                      const Spacer(),
                      Text(
                        '${percent.round()}%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (percent / 100).clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: AppPalette.of(context).border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
