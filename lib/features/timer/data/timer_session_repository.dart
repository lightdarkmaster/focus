import 'package:sqflite/sqflite.dart';

import 'package:focus/core/database/app_database.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

enum HistoryRange {
  today,
  yesterday,
  last7Days,
  last30Days,
  thisMonth,
  custom,
  all;

  String get label {
    switch (this) {
      case HistoryRange.today:
        return 'Today';
      case HistoryRange.yesterday:
        return 'Yesterday';
      case HistoryRange.last7Days:
        return 'Last 7 days';
      case HistoryRange.last30Days:
        return 'Last 30 days';
      case HistoryRange.thisMonth:
        return 'This month';
      case HistoryRange.custom:
        return 'Custom range';
      case HistoryRange.all:
        return 'All time';
    }
  }
}

enum SessionKindFilter { all, focusOnly, breaksOnly }

class HistoryFilter {
  const HistoryFilter({
    this.range = HistoryRange.last7Days,
    this.kind = SessionKindFilter.all,
    this.search = '',
    this.customStart,
    this.customEnd,
  });

  final HistoryRange range;
  final SessionKindFilter kind;
  final String search;
  final DateTime? customStart;
  final DateTime? customEnd;

  HistoryFilter copyWith({
    HistoryRange? range,
    SessionKindFilter? kind,
    String? search,
    DateTime? customStart,
    DateTime? customEnd,
    bool clearCustomDates = false,
  }) {
    return HistoryFilter(
      range: range ?? this.range,
      kind: kind ?? this.kind,
      search: search ?? this.search,
      customStart: clearCustomDates ? null : (customStart ?? this.customStart),
      customEnd: clearCustomDates ? null : (customEnd ?? this.customEnd),
    );
  }

  (DateTime start, DateTime end)? resolveBounds(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    switch (range) {
      case HistoryRange.today:
        return (today, today);
      case HistoryRange.yesterday:
        final yesterday = DateUtilsX.addDays(today, -1);
        return (yesterday, yesterday);
      case HistoryRange.last7Days:
        return (DateUtilsX.addDays(today, -6), today);
      case HistoryRange.last30Days:
        return (DateUtilsX.addDays(today, -29), today);
      case HistoryRange.thisMonth:
        return (DateTime(now.year, now.month, 1), today);
      case HistoryRange.custom:
        if (customStart == null || customEnd == null) return null;
        final start = DateTime(
          customStart!.year,
          customStart!.month,
          customStart!.day,
        );
        final end = DateTime(customEnd!.year, customEnd!.month, customEnd!.day);
        return start.isAfter(end) ? (end, start) : (start, end);
      case HistoryRange.all:
        return null;
    }
  }
}

class DailyFocusSummary {
  const DailyFocusSummary({
    required this.focusSeconds,
    required this.breakSeconds,
    required this.completedSessions,
    required this.interruptedSessions,
  });

  final int focusSeconds;
  final int breakSeconds;
  final int completedSessions;
  final int interruptedSessions;
}

/// CRUD and aggregation for focus session history.
class TimerSessionRepository {
  TimerSessionRepository(this._db);

  final AppDatabase _db;

  /// Returns all sessions ordered newest first, with associated note IDs.
  Future<List<TimerSession>> getAll() async {
    final rows = await _db.query('timer_sessions', orderBy: 'start_time DESC');
    return _attachNoteIds(rows.map(TimerSession.fromMap).toList());
  }

  Future<List<TimerSession>> getFiltered(
    HistoryFilter filter, {
    DateTime? now,
  }) async {
    final reference = now ?? DateTime.now();
    final bounds = filter.resolveBounds(reference);
    final conditions = <String>[];
    final args = <Object?>[];

    if (bounds != null) {
      conditions.add('start_time >= ? AND start_time <= ?');
      args.add(DateUtilsX.utcIso(DateUtilsX.utcStartOfLocalDay(bounds.$1)));
      args.add(DateUtilsX.utcIso(DateUtilsX.utcEndOfLocalDay(bounds.$2)));
    }

    final rows = await _db.query(
      'timer_sessions',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: conditions.isEmpty ? null : args,
      orderBy: 'start_time DESC',
    );

    var sessions = rows.map(TimerSession.fromMap).toList();
    switch (filter.kind) {
      case SessionKindFilter.focusOnly:
        sessions = sessions.where((s) => s.sessionType.isFocus).toList();
      case SessionKindFilter.breaksOnly:
        sessions = sessions.where((s) => s.sessionType.isBreak).toList();
      case SessionKindFilter.all:
        break;
    }

    final search = filter.search.trim().toLowerCase();
    if (search.isNotEmpty) {
      sessions = sessions.where((s) {
        final localStart = s.start.toLocal();
        return s.sessionType.label.toLowerCase().contains(search) ||
            s.status.label.toLowerCase().contains(search) ||
            DateUtilsX.dateKey(localStart).contains(search) ||
            DateUtilsX.formatShortDate(localStart)
                .toLowerCase()
                .contains(search);
      }).toList();
    }

    return _attachNoteIds(sessions);
  }

  Future<TimerSession?> getById(String id) async {
    final rows = await _db.query(
      'timer_sessions',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (await _attachNoteIds([TimerSession.fromMap(rows.first)])).first;
  }

  /// Inserts a session idempotently by primary key to prevent duplicates.
  Future<TimerSession> save(
    TimerSession session, {
    bool recalculateDailyStats = true,
  }) async {
    final values = session.toMap();
    // A preset can be deleted while its timer runs; don't violate the FK.
    if (session.presetId != null) {
      final preset = await _db.query(
        'timer_presets',
        columns: <String>['id'],
        where: 'id = ?',
        whereArgs: <Object?>[session.presetId],
      );
      if (preset.isEmpty) values['preset_id'] = null;
    }
    await _db.insert(
      'timer_sessions',
      values,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    if (recalculateDailyStats) {
      await recalculateStatisticsForDay(session.start.toLocal());
    }
    return session;
  }

  Future<TimerSession> update(TimerSession session) async {
    final existing = await getById(session.id);
    final updated = session.copyWith(updatedAt: DateTime.now().toUtc());
    await _db.update(
      'timer_sessions',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[updated.id],
    );
    if (existing != null) {
      await recalculateStatisticsForDay(existing.start.toLocal());
    }
    await recalculateStatisticsForDay(updated.start.toLocal());
    return updated;
  }

  Future<void> delete(String id) async {
    final existing = await getById(id);
    await _db.delete(
      'timer_sessions',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    if (existing != null) {
      await recalculateStatisticsForDay(existing.start.toLocal());
    }
  }

  Future<void> clearAll() async {
    await _db.transaction((txn) async {
      await txn.delete('timer_sessions');
      await txn.delete('daily_statistics');
    });
  }

  /// Recomputes the daily_statistics cache for one local calendar day from
  /// actual session records (never treats the cache as the source of truth).
  Future<DailyFocusSummary> recalculateStatisticsForDay(
    DateTime localDay,
  ) async {
    final key = DateUtilsX.dateKey(localDay);
    final start = DateUtilsX.utcIso(DateUtilsX.utcStartOfLocalDay(localDay));
    final end = DateUtilsX.utcIso(DateUtilsX.utcEndOfLocalDay(localDay));
    final rows = await _db.rawQuery(
      '''
      SELECT session_type, status, completed_duration, planned_duration,
             actual_duration
      FROM timer_sessions
      WHERE start_time >= ? AND start_time <= ?
      ''',
      <Object?>[start, end],
    );

    var focus = 0;
    var breaks = 0;
    var completed = 0;
    var interrupted = 0;
    for (final row in rows) {
      final type = SessionType.fromString(row['session_type'] as String?);
      final status = SessionStatus.fromString(row['status'] as String?);
      final planned = (row['planned_duration'] as num?)?.toInt() ?? 0;
      final actual = (row['actual_duration'] as num?)?.toInt() ?? 0;
      final rawCompleted = row['completed_duration'] != null
          ? (row['completed_duration'] as num).toInt()
          : (actual < planned ? actual : planned);
      final duration = rawCompleted < 0 ? 0 : rawCompleted;

      if (status == SessionStatus.completed ||
          status == SessionStatus.interrupted) {
        if (type.isFocus) focus += duration;
        if (type.isBreak) breaks += duration;
      }
      if (status == SessionStatus.completed && type.isFocus) completed++;
      if (status == SessionStatus.interrupted && type.isFocus) interrupted++;
    }

    final summary = DailyFocusSummary(
      focusSeconds: focus,
      breakSeconds: breaks,
      completedSessions: completed,
      interruptedSessions: interrupted,
    );

    await _db.transaction((txn) async {
      await txn.delete(
        'daily_statistics',
        where: 'date = ?',
        whereArgs: <Object?>[key],
      );
      await txn.insert('daily_statistics', <String, Object?>{
        'id': key,
        'date': key,
        'total_focus_seconds': focus,
        'total_break_seconds': breaks,
        'completed_sessions': completed,
        'interrupted_sessions': interrupted,
        'updated_at': DateUtilsX.utcIso(DateTime.now().toUtc()),
      });
    });
    return summary;
  }

  Future<DailyFocusSummary> getDailySummary(DateTime localDay) async {
    final rows = await _db.query(
      'daily_statistics',
      where: 'date = ?',
      whereArgs: <Object?>[DateUtilsX.dateKey(localDay)],
      limit: 1,
    );
    if (rows.isEmpty) return recalculateStatisticsForDay(localDay);
    final row = rows.first;
    return DailyFocusSummary(
      focusSeconds: (row['total_focus_seconds'] as num?)?.toInt() ?? 0,
      breakSeconds: (row['total_break_seconds'] as num?)?.toInt() ?? 0,
      completedSessions: (row['completed_sessions'] as num?)?.toInt() ?? 0,
      interruptedSessions: (row['interrupted_sessions'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> recalculateAllStatistics() async {
    await _db.delete('daily_statistics');
    final rows = await _db.query(
      'timer_sessions',
      columns: <String>['start_time'],
    );
    final days = <DateTime>{};
    for (final row in rows) {
      final local = DateUtilsX.parseUtc(row['start_time'] as String? ?? '')
          .toLocal();
      days.add(DateTime(local.year, local.month, local.day));
    }
    for (final day in days) {
      await recalculateStatisticsForDay(day);
    }
  }

  Future<List<TimerSession>> _attachNoteIds(List<TimerSession> sessions) async {
    if (sessions.isEmpty) return sessions;
    final rows = await _db.query(
      'notes',
      columns: <String>['id', 'session_id'],
      where: 'session_id IS NOT NULL',
    );
    final bySession = <String, String>{
      for (final row in rows)
        if (row['session_id'] != null)
          row['session_id'] as String: row['id'] as String,
    };
    return sessions
        .map((s) => s.copyWith(noteId: bySession[s.id], updatedAt: s.updatedAt))
        .toList();
  }
}
