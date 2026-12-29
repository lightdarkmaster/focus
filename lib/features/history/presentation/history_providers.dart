import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/providers/app_providers.dart';

class HistoryState {
  const HistoryState({
    this.sessions = const <TimerSession>[],
    this.filter = const HistoryFilter(),
    this.loading = true,
    this.error,
  });

  final List<TimerSession> sessions;
  final HistoryFilter filter;
  final bool loading;
  final Object? error;
}

class HistoryNotifier extends Notifier<HistoryState> {
  int _loadGeneration = 0;

  @override
  HistoryState build() {
    Future<void>.microtask(load);
    return const HistoryState();
  }

  Future<void> load({HistoryFilter? filter}) async {
    final activeFilter = filter ?? state.filter;
    state = HistoryState(
      sessions: state.sessions,
      filter: activeFilter,
      loading: true,
    );
    final generation = ++_loadGeneration;
    try {
      final sessions = await ref
          .read(sessionRepositoryProvider)
          .getFiltered(activeFilter);
      if (generation != _loadGeneration) return;
      state = HistoryState(
        sessions: sessions,
        filter: activeFilter,
        loading: false,
      );
    } catch (error) {
      if (generation != _loadGeneration) return;
      state = HistoryState(
        sessions: state.sessions,
        filter: activeFilter,
        loading: false,
        error: error,
      );
    }
  }

  Future<void> setFilter(HistoryFilter filter) => load(filter: filter);

  Future<void> delete(String id) async {
    await ref.read(sessionRepositoryProvider).delete(id);
    await load();
    ref.invalidate(allSessionsProvider);
    ref.invalidate(dailyTotalsProvider);
  }

  Future<void> updateSession(TimerSession session) async {
    await ref.read(sessionRepositoryProvider).update(session);
    await load();
    ref.invalidate(allSessionsProvider);
    ref.invalidate(dailyTotalsProvider);
  }

  Future<void> clearAll() async {
    await ref.read(sessionRepositoryProvider).clearAll();
    await load();
    ref.invalidate(allSessionsProvider);
    ref.invalidate(dailyTotalsProvider);
  }
}

final sessionHistoryProvider = NotifierProvider<HistoryNotifier, HistoryState>(
  HistoryNotifier.new,
);

final allSessionsProvider = FutureProvider<List<TimerSession>>((ref) async {
  ref.watch(sessionHistoryProvider);
  return ref.read(sessionRepositoryProvider).getAll();
});

final sessionByIdProvider = FutureProvider.family<TimerSession?, String>((
  ref,
  id,
) async {
  ref.watch(sessionHistoryProvider);
  return ref.read(sessionRepositoryProvider).getById(id);
});

class DailyTotals {
  const DailyTotals({
    required this.today,
    required this.week,
    required this.month,
    required this.todayCompleted,
  });

  final int today;
  final int week;
  final int month;
  final int todayCompleted;

  String get todayLabel => DurationUtilsX.compact(today);
  String get weekLabel => DurationUtilsX.compact(week);
  String get monthLabel => DurationUtilsX.compact(month);
}

final dailyTotalsProvider = FutureProvider<DailyTotals>((ref) async {
  ref.watch(sessionHistoryProvider);
  final repo = ref.read(sessionRepositoryProvider);
  final now = DateTime.now();
  // Derived from `now` so the week rolls over while the app stays open.
  final weekStart = DateUtilsX.startOfWeek(
    now,
    ref.watch(appSettingsProvider).startOfWeek.weekday,
  );

  final todaySummary = await repo.getDailySummary(now);
  final sessions = await repo.getAll();

  var weekSeconds = 0;
  var monthSeconds = 0;
  final monthStart = DateTime(now.year, now.month, 1);
  for (final session in sessions) {
    if (!session.countsTowardFocus) continue;
    final local = session.start.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (!day.isBefore(weekStart) && !day.isAfter(now)) {
      weekSeconds += session.completedDuration;
    }
    if (!day.isBefore(monthStart) && !day.isAfter(now)) {
      monthSeconds += session.completedDuration;
    }
  }

  return DailyTotals(
    today: todaySummary.focusSeconds,
    week: weekSeconds,
    month: monthSeconds,
    todayCompleted: todaySummary.completedSessions,
  );
});
