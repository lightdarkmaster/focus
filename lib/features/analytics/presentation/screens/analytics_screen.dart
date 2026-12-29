import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/analytics/domain/productivity_service.dart';
import 'package:focus/features/analytics/presentation/analytics_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';

enum AnalyticsPeriod { daily, weekly, monthly }

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.daily;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final statsAsync = ref.watch(productivityStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productivityStatsProvider);
          await ref.read(productivityStatsProvider.future);
        },
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Could not load analytics: $error')),
          data: (stats) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: <Widget>[
              SegmentedButton<AnalyticsPeriod>(
                segments: const <ButtonSegment<AnalyticsPeriod>>[
                  ButtonSegment(
                    value: AnalyticsPeriod.daily,
                    label: Text('Daily'),
                  ),
                  ButtonSegment(
                    value: AnalyticsPeriod.weekly,
                    label: Text('Weekly'),
                  ),
                  ButtonSegment(
                    value: AnalyticsPeriod.monthly,
                    label: Text('Monthly'),
                  ),
                ],
                selected: <AnalyticsPeriod>{_period},
                onSelectionChanged: (value) =>
                    setState(() => _period = value.first),
              ),
              const SizedBox(height: 20),
              _SummaryGrid(stats: stats),
              const SizedBox(height: 20),
              _BarChartCard(
                title: switch (_period) {
                  AnalyticsPeriod.daily => 'Last 7 days',
                  AnalyticsPeriod.weekly => 'Last 6 weeks',
                  AnalyticsPeriod.monthly => 'Last 6 months',
                },
                points: switch (_period) {
                  AnalyticsPeriod.daily => stats.daily,
                  AnalyticsPeriod.weekly => stats.weekly,
                  AnalyticsPeriod.monthly => stats.monthly,
                },
                primary: theme.colorScheme.primary,
                secondary: palette.success,
                muted: theme.textTheme.bodySmall?.color ?? Colors.grey,
                gridColor: palette.border,
              ),
              const SizedBox(height: 16),
              _HighlightsCard(stats: stats),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.stats});

  final ProductivityStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metrics = <(IconData, String, String)>[
      (
        LucideIcons.flame,
        'Total focus',
        DurationUtilsX.hours(stats.totalFocusSeconds),
      ),
      (
        LucideIcons.checkCircle2,
        'Completed',
        '${stats.completedFocusSessions}',
      ),
      (
        LucideIcons.timer,
        'Average',
        DurationUtilsX.compact(stats.averageFocusDuration),
      ),
      (
        LucideIcons.zap,
        'Longest',
        DurationUtilsX.compact(stats.longestFocusSession),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: metrics
              .map(
                (item) => SizedBox(
                  width: cardWidth,
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          item.$1,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(item.$2, style: theme.textTheme.labelSmall),
                              const SizedBox(height: 4),
                              Text(item.$3, style: theme.textTheme.titleMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard({
    required this.title,
    required this.points,
    required this.primary,
    required this.secondary,
    required this.muted,
    required this.gridColor,
  });

  final String title;
  final List<ProductivityPoint> points;
  final Color primary;
  final Color secondary;
  final Color muted;
  final Color gridColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxMinutes = points
        .map(
          (p) =>
              (p.focusSeconds > p.breakSeconds
                  ? p.focusSeconds
                  : p.breakSeconds) /
              60.0,
        )
        .fold(0.0, (a, b) => a > b ? a : b);
    final maxY = maxMinutes <= 0
        ? 30.0
        : ((maxMinutes / 15).ceil() * 15.0).clamp(15.0, 10000.0);
    final groups = <BarChartGroupData>[
      for (var i = 0; i < points.length; i++)
        BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: points[i].focusSeconds / 60.0,
              color: primary,
              width: 12,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(5),
              ),
            ),
            BarChartRodData(
              toY: points[i].breakSeconds / 60.0,
              color: secondary,
              width: 12,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(5),
              ),
            ),
          ],
        ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleMedium),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _LegendDot(color: primary, label: 'Focus'),
                  const SizedBox(width: 12),
                  _LegendDot(color: secondary, label: 'Break'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                barGroups: groups,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: gridColor, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: maxY / 4,
                      getTitlesWidget: (value, _) => Text(
                        '${value.round()}m',
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            points[index].label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => theme.colorScheme.surface,
                    getTooltipItem: (group, _, rod, rodIndex) {
                      final point = points[group.x];
                      final seconds = rodIndex == 0
                          ? point.focusSeconds
                          : point.breakSeconds;
                      return BarTooltipItem(
                        '${rodIndex == 0 ? 'Focus' : 'Break'}: '
                        '${DurationUtilsX.compact(seconds)}',
                        theme.textTheme.bodySmall ??
                            const TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _HighlightsCard extends StatelessWidget {
  const _HighlightsCard({required this.stats});

  final ProductivityStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <(IconData, String, String)>[
      (LucideIcons.flame, 'Current streak', '${stats.currentStreak} days'),
      (LucideIcons.award, 'Longest streak', '${stats.longestStreak} days'),
      (
        LucideIcons.sun,
        'Best day',
        stats.bestDayKey == null
            ? '—'
            : '${DateUtilsX.formatDateKey(stats.bestDayKey!)} · '
                  '${DurationUtilsX.compact(stats.bestDaySeconds)}',
      ),
      (
        LucideIcons.coffee,
        'Total break time',
        DurationUtilsX.compact(stats.totalBreakSeconds),
      ),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Milestones', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: <Widget>[
                    Icon(item.$1, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.$2, style: theme.textTheme.bodyMedium),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.55,
                      ),
                      child: Text(
                        item.$3,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
