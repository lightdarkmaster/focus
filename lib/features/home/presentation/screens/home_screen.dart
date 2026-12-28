import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/home/widgets/daily_stats_card.dart';
import 'package:focus/features/home/widgets/greeting_header.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/candle_timer_widget.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/section_header.dart';
import 'package:focus/shared/widgets/status_badge.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final presets = ref.watch(presetsListProvider);
    final defaultPreset = presets
        .where((p) => p.id == settings.defaultPresetId)
        .firstOrNull;
    final recent =
        ref.watch(allSessionsProvider).value?.take(3).toList() ??
            const <TimerSession>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candle Focus'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Analytics',
            icon: const Icon(LucideIcons.barChart3),
            onPressed: () => context.push('/analytics'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(sessionHistoryProvider.notifier).load();
          await ref.read(appSettingsProvider.notifier).load();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: <Widget>[
            const GreetingHeader(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    theme.colorScheme.primary.withValues(alpha: 0.10),
                    theme.colorScheme.surface,
                    theme.colorScheme.surface,
                  ],
                ),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.10)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    blurRadius: 40,
                    spreadRadius: 2,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      InkWell(
                        onTap: () => context.push('/presets'),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(LucideIcons.slidersHorizontal,
                                  size: 15, color: theme.colorScheme.primary),
                              const SizedBox(width: 6),
                              Text(
                                defaultPreset?.name ?? 'Focus',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Full-screen timer',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(LucideIcons.maximize2, size: 18),
                        onPressed: () => context.push('/timer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const CandleTimerWidget(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const DailyStatsCard(),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Quick actions',
              action: 'Presets',
              onAction: () => context.push('/presets'),
            ),
            const SizedBox(height: 12),
            _QuickActions(),
            const SizedBox(height: 26),
            SectionHeader(
              title: 'Recent sessions',
              action: 'View all',
              onAction: () => context.go('/history'),
            ),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              AppCard(
                child: Text(
                  'No sessions yet. Light the candle to begin your first focus.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              ...recent.map((session) => _RecentSessionTile(session: session)),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = <(IconData, String, String)>[
      (LucideIcons.timer, 'Presets', '/presets'),
      (LucideIcons.stickyNote, 'Notes', '/notes'),
      (LucideIcons.barChart3, 'Analytics', '/analytics'),
      (LucideIcons.calendarDays, 'History', '/history'),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: 84,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return AppCard(
          padding: const EdgeInsets.all(8),
          shadow: false,
          // Notes and History are bottom-bar tabs, so switch to them.
          onTap: () => item.$3 == '/notes' || item.$3 == '/history'
              ? context.go(item.$3)
              : context.push(item.$3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(item.$1, size: 22, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                item.$2,
                style: theme.textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentSessionTile extends ConsumerWidget {
  const _RecentSessionTile({required this.session});

  final TimerSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push('/history/${session.id}'),
        child: Row(
          children: <Widget>[
            Icon(
              session.sessionType.isFocus
                  ? LucideIcons.flame
                  : LucideIcons.coffee,
              size: 19,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(session.sessionType.shortLabel,
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${DateUtilsX.relativeDayLabel(
                      DateUtilsX.dateKey(session.localStart!),
                      DateTime.now(),
                    )} · ${DateUtilsX.formatTime(session.localStart!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            StatusBadge(status: session.status),
            const SizedBox(width: 10),
            Text(
              DurationUtilsX.compact(session.completedDuration),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

