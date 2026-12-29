import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

class ProductivityPoint {
  const ProductivityPoint({
    required this.label,
    required this.key,
    required this.focusSeconds,
    required this.breakSeconds,
  });

  final String label;
  final String key;
  final int focusSeconds;
  final int breakSeconds;
}

class ProductivityStats {
  const ProductivityStats({
    required this.totalFocusSeconds,
    required this.totalBreakSeconds,
    required this.completedFocusSessions,
    required this.averageFocusDuration,
    required this.longestFocusSession,
    required this.currentStreak,
    required this.longestStreak,
    required this.bestDayKey,
    required this.bestDaySeconds,
    required this.daily,
    required this.weekly,
    required this.monthly,
  });

  final int totalFocusSeconds;
  final int totalBreakSeconds;
  final int completedFocusSessions;
  final int averageFocusDuration;
  final int longestFocusSession;
  final int currentStreak;
  final int longestStreak;
  final String? bestDayKey;
  final int bestDaySeconds;
  final List<ProductivityPoint> daily;
  final List<ProductivityPoint> weekly;
  final List<ProductivityPoint> monthly;
}

/// Derives every productivity metric directly from session records.
abstract final class ProductivityService {
  static ProductivityStats compute(
    List<TimerSession> sessions, {
    DateTime? now,
    int startOfWeek = 1,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final focusByDay = <String, int>{};
    final breakByDay = <String, int>{};
    final completedFocusDays = <String>{};

    var completedFocus = 0;
    var completedFocusSeconds = 0;
    var longestFocus = 0;
    var totalFocus = 0;
    var totalBreak = 0;

    for (final session in sessions) {
      if (session.status == SessionStatus.cancelled ||
          session.status == SessionStatus.running ||
          session.status == SessionStatus.paused) {
        continue;
      }
      final key = DateUtilsX.dateKey(session.start.toLocal());
      final duration = session.completedDuration < 0
          ? 0
          : session.completedDuration;
      if (session.sessionType.isFocus) {
        totalFocus += duration;
        focusByDay[key] = (focusByDay[key] ?? 0) + duration;
        if (session.status == SessionStatus.completed) {
          completedFocus++;
          completedFocusSeconds += duration;
          completedFocusDays.add(key);
          if (duration > longestFocus) longestFocus = duration;
        }
      } else if (session.sessionType.isBreak) {
        totalBreak += duration;
        breakByDay[key] = (breakByDay[key] ?? 0) + duration;
      }
    }

    final average = completedFocus == 0
        ? 0
        : completedFocusSeconds ~/ completedFocus;

    String? bestKey;
    var bestSeconds = 0;
    for (final entry in focusByDay.entries) {
      if (entry.value > bestSeconds) {
        bestSeconds = entry.value;
        bestKey = entry.key;
      }
    }

    return ProductivityStats(
      totalFocusSeconds: totalFocus,
      totalBreakSeconds: totalBreak,
      completedFocusSessions: completedFocus,
      averageFocusDuration: average,
      longestFocusSession: longestFocus,
      currentStreak: _currentStreak(completedFocusDays, today),
      longestStreak: _longestStreak(completedFocusDays),
      bestDayKey: bestKey,
      bestDaySeconds: bestSeconds,
      daily: _dailyPoints(focusByDay, breakByDay, today),
      weekly: _weeklyPoints(focusByDay, breakByDay, today, startOfWeek),
      monthly: _monthlyPoints(focusByDay, breakByDay, today),
    );
  }

  static int currentStreak(List<TimerSession> sessions, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final days = <String>{
      for (final s in sessions)
        if (s.sessionType.isFocus && s.status == SessionStatus.completed)
          DateUtilsX.dateKey(s.start.toLocal()),
    };
    return _currentStreak(days, DateTime(today.year, today.month, today.day));
  }

  static int longestStreak(List<TimerSession> sessions) {
    final days = <String>{
      for (final s in sessions)
        if (s.sessionType.isFocus && s.status == SessionStatus.completed)
          DateUtilsX.dateKey(s.start.toLocal()),
    };
    return _longestStreak(days);
  }

  static int _currentStreak(Set<String> daysWithFocus, DateTime today) {
    var cursor = today;
    if (!daysWithFocus.contains(DateUtilsX.dateKey(cursor))) {
      cursor = DateUtilsX.addDays(cursor, -1);
      if (!daysWithFocus.contains(DateUtilsX.dateKey(cursor))) return 0;
    }
    var streak = 0;
    while (daysWithFocus.contains(DateUtilsX.dateKey(cursor))) {
      streak++;
      cursor = DateUtilsX.addDays(cursor, -1);
    }
    return streak;
  }

  static int _longestStreak(Set<String> daysWithFocus) {
    if (daysWithFocus.isEmpty) return 0;
    final sorted = daysWithFocus.toList()..sort();
    var longest = 1;
    var running = 1;
    for (var i = 1; i < sorted.length; i++) {
      final prev = DateUtilsX.localDayFromKey(sorted[i - 1]);
      final current = DateUtilsX.localDayFromKey(sorted[i]);
      if (DateUtilsX.daysBetween(prev, current) == 1) {
        running++;
      } else {
        running = 1;
      }
      if (running > longest) longest = running;
    }
    return longest;
  }

  static List<ProductivityPoint> _dailyPoints(
    Map<String, int> focusByDay,
    Map<String, int> breakByDay,
    DateTime today,
  ) {
    return List.generate(7, (index) {
      final day = DateUtilsX.addDays(today, index - 6);
      final key = DateUtilsX.dateKey(day);
      return ProductivityPoint(
        key: key,
        label: DateUtilsX.formatWeekday(day),
        focusSeconds: focusByDay[key] ?? 0,
        breakSeconds: breakByDay[key] ?? 0,
      );
    });
  }

  static List<ProductivityPoint> _weeklyPoints(
    Map<String, int> focusByDay,
    Map<String, int> breakByDay,
    DateTime today,
    int startWeekday,
  ) {
    final currentWeekStart = DateUtilsX.startOfWeek(today, startWeekday);
    return List.generate(6, (index) {
      final weekStart = DateUtilsX.addDays(currentWeekStart, -7 * (5 - index));
      final keys = DateUtilsX.dateKeysInRange(
        weekStart,
        DateUtilsX.addDays(weekStart, 6),
      );
      var focus = 0;
      var breakSeconds = 0;
      for (final key in keys) {
        focus += focusByDay[key] ?? 0;
        breakSeconds += breakByDay[key] ?? 0;
      }
      return ProductivityPoint(
        key: DateUtilsX.dateKey(weekStart),
        label: index == 5
            ? 'This wk'
            : '${DateUtilsX.formatMonth(weekStart)} ${weekStart.day}',
        focusSeconds: focus,
        breakSeconds: breakSeconds,
      );
    });
  }

  static List<ProductivityPoint> _monthlyPoints(
    Map<String, int> focusByDay,
    Map<String, int> breakByDay,
    DateTime today,
  ) {
    return List.generate(6, (index) {
      final monthOffset = 5 - index;
      final month = DateTime(today.year, today.month - monthOffset, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 0);
      final keys = DateUtilsX.dateKeysInRange(month, nextMonth);
      var focus = 0;
      var breakSeconds = 0;
      for (final key in keys) {
        focus += focusByDay[key] ?? 0;
        breakSeconds += breakByDay[key] ?? 0;
      }
      return ProductivityPoint(
        key: '${month.year}-${month.month.toString().padLeft(2, '0')}',
        label: DateUtilsX.formatMonth(month),
        focusSeconds: focus,
        breakSeconds: breakSeconds,
      );
    });
  }
}
