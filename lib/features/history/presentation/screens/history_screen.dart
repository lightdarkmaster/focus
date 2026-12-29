import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/empty_state.dart';
import 'package:focus/shared/widgets/section_header.dart';
import 'package:focus/shared/widgets/status_badge.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(sessionHistoryProvider).filter.search;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(sessionHistoryProvider);
    final filter = state.filter;
    final grouped = <String, List<TimerSession>>{};
    for (final session in state.sessions) {
      final key = DateUtilsX.dateKey(session.start.toLocal());
      grouped.putIfAbsent(key, () => <TimerSession>[]).add(session);
    }
    var totalFocus = 0;
    for (final session in state.sessions) {
      if (session.countsTowardFocus) totalFocus += session.completedDuration;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Analytics',
            icon: const Icon(LucideIcons.barChart3),
            onPressed: () => context.push('/analytics'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: ref.read(sessionHistoryProvider.notifier).load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            TextField(
              controller: _searchController,
              onChanged: (value) => ref
                  .read(sessionHistoryProvider.notifier)
                  .setFilter(filter.copyWith(search: value)),
              decoration: InputDecoration(
                hintText: 'Search sessions or dates',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(sessionHistoryProvider.notifier)
                              .setFilter(filter.copyWith(search: ''));
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: HistoryRange.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final range = HistoryRange.values[index];
                  final selected = filter.range == range;
                  return ChoiceChip(
                    label: Text(range.label),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(sessionHistoryProvider.notifier)
                        .setFilter(filter.copyWith(range: range)),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: selected ? theme.colorScheme.primary : null,
                    ),
                  );
                },
              ),
            ),
            if (filter.range == HistoryRange.custom) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickCustomRange(context, filter),
                      icon: const Icon(LucideIcons.calendarDays, size: 16),
                      label: Text(
                        filter.customStart == null || filter.customEnd == null
                            ? 'Pick range'
                            : '${DateUtilsX.formatShortDate(filter.customStart!)} – '
                                  '${DateUtilsX.formatShortDate(filter.customEnd!)}',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SegmentedButton<SessionKindFilter>(
              segments: const <ButtonSegment<SessionKindFilter>>[
                ButtonSegment(value: SessionKindFilter.all, label: Text('All')),
                ButtonSegment(
                  value: SessionKindFilter.focusOnly,
                  label: Text('Focus'),
                ),
                ButtonSegment(
                  value: SessionKindFilter.breaksOnly,
                  label: Text('Breaks'),
                ),
              ],
              selected: <SessionKindFilter>{filter.kind},
              onSelectionChanged: (selection) => ref
                  .read(sessionHistoryProvider.notifier)
                  .setFilter(filter.copyWith(kind: selection.first)),
            ),
            const SizedBox(height: 18),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Icon(LucideIcons.flame, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${state.sessions.length} session${state.sessions.length == 1 ? '' : 's'}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    DurationUtilsX.compact(totalFocus),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('focus', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (state.loading && state.sessions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.sessions.isEmpty)
              EmptyState(
                icon: LucideIcons.history,
                title: 'Nothing here yet',
                message: 'Try another date range, or light a candle to create your first session.',
              )
            else
              ...grouped.entries.map((entry) {
                var dayFocus = 0;
                for (final s in entry.value) {
                  if (s.countsTowardFocus) dayFocus += s.completedDuration;
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionHeader(
                      title: DateUtilsX.relativeDayLabel(
                        entry.key,
                        DateTime.now(),
                      ),
                      subtitle:
                          '${entry.value.length} sessions · '
                          '${DurationUtilsX.compact(dayFocus)} focus',
                    ),
                    const SizedBox(height: 10),
                    ...entry.value.map(
                      (session) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SessionTile(session: session),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomRange(
    BuildContext context,
    HistoryFilter filter,
  ) async {
    final now = DateTime.now();
    final start = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: filter.customStart != null && filter.customEnd != null
          ? DateTimeRange(start: filter.customStart!, end: filter.customEnd!)
          : null,
    );
    if (start == null || !mounted) return;
    ref
        .read(sessionHistoryProvider.notifier)
        .setFilter(
          filter.copyWith(
            range: HistoryRange.custom,
            customStart: start.start,
            customEnd: start.end,
          ),
        );
  }
}

class _SessionTile extends ConsumerWidget {
  const _SessionTile({required this.session});

  final TimerSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => context.push('/history/${session.id}'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final badgeMaxWidth = constraints.maxWidth * 0.32;
          return Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  session.sessionType.isFocus
                      ? LucideIcons.flame
                      : LucideIcons.coffee,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            session.sessionType.shortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (session.noteId != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Icon(
                            LucideIcons.stickyNote,
                            size: 13,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ],
                        if (session.manuallyAdjusted) ...<Widget>[
                          const SizedBox(width: 6),
                          Icon(
                            LucideIcons.pencil,
                            size: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${DateUtilsX.formatTime(session.localStart!)} · '
                      '${DurationUtilsX.compact(session.completedDuration)} / '
                      '${DurationUtilsX.compact(session.plannedDuration)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: badgeMaxWidth),
                child: StatusBadge(status: session.status),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                onSelected: (value) async {
                  if (value == 'edit') {
                    context.push('/history/${session.id}/edit');
                  } else if (value == 'delete') {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Delete session?',
                      message: 'This session will be removed from history and statistics.',
                    );
                    if (confirmed) {
                      await ref
                          .read(sessionHistoryProvider.notifier)
                          .delete(session.id);
                    }
                  }
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
