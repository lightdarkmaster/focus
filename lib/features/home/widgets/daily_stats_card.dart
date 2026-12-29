import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/analytics/presentation/analytics_providers.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';

class DailyStatsCard extends ConsumerWidget {
  const DailyStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final totals = ref.watch(dailyTotalsProvider).value;
    final stats = ref.watch(productivityStatsProvider).value;
    final goalSeconds = ref.watch(appSettingsProvider).dailyFocusGoalSeconds;
    final percent = totals == null
        ? 0.0
        : DurationUtilsX.percentage(totals.today, goalSeconds);

    final items = <(IconData, String, String)>[
      (
        LucideIcons.flame,
        'Focus today',
        DurationUtilsX.compact(totals?.today ?? 0),
      ),
      (LucideIcons.checkCircle2, 'Sessions', '${totals?.todayCompleted ?? 0}'),
      (LucideIcons.target, 'Daily goal', DurationUtilsX.compact(goalSeconds)),
      (LucideIcons.crown, 'Streak', '${stats?.currentStreak ?? 0} days'),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('Today at a glance', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                '${percent.round()}% of goal',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 76,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isDark = theme.brightness == Brightness.dark;
              return Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(item.$1, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            item.$2,
                            style: theme.textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
