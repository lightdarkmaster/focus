import 'dart:convert';

import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

/// Persisted snapshot of an in-progress timer. Timestamps are UTC so
/// remaining time can be recomputed accurately after restarts or backgrounding.
class ActiveTimerState {
  const ActiveTimerState({
    required this.sessionId,
    required this.sessionType,
    required this.plannedDuration,
    required this.startTime,
    required this.segmentStartedAt,
    required this.accumulatedElapsedSeconds,
    required this.status,
    this.pauseTime,
    this.presetId,
  });

  final String sessionId;
  final SessionType sessionType;
  final int plannedDuration; // seconds
  final DateTime startTime; // original session start (UTC)
  final DateTime segmentStartedAt; // start of current running segment (UTC)
  final int accumulatedElapsedSeconds; // completed running segments (seconds)
  final SessionStatus status; // running or paused
  final DateTime? pauseTime; // UTC, set while paused
  final String? presetId;

  bool get isRunning => status == SessionStatus.running;

  ActiveTimerState copyWith({
    String? sessionId,
    SessionType? sessionType,
    int? plannedDuration,
    DateTime? startTime,
    DateTime? segmentStartedAt,
    int? accumulatedElapsedSeconds,
    SessionStatus? status,
    DateTime? pauseTime,
    bool clearPauseTime = false,
    String? presetId,
    bool clearPresetId = false,
  }) {
    return ActiveTimerState(
      sessionId: sessionId ?? this.sessionId,
      sessionType: sessionType ?? this.sessionType,
      plannedDuration: plannedDuration ?? this.plannedDuration,
      startTime: startTime ?? this.startTime,
      segmentStartedAt: segmentStartedAt ?? this.segmentStartedAt,
      accumulatedElapsedSeconds:
          accumulatedElapsedSeconds ?? this.accumulatedElapsedSeconds,
      status: status ?? this.status,
      pauseTime: clearPauseTime ? null : (pauseTime ?? this.pauseTime),
      presetId: clearPresetId ? null : (presetId ?? this.presetId),
    );
  }

  String toJson() => jsonEncode(<String, Object?>{
        'sessionId': sessionId,
        'sessionType': sessionType.name,
        'plannedDuration': plannedDuration,
        'startTime': DateUtilsX.utcIso(startTime),
        'segmentStartedAt': DateUtilsX.utcIso(segmentStartedAt),
        'accumulatedElapsedSeconds': accumulatedElapsedSeconds,
        'pauseTime': pauseTime == null ? null : DateUtilsX.utcIso(pauseTime!),
        'status': status.name,
        'presetId': presetId,
      });

  factory ActiveTimerState.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final start = DateUtilsX.parseUtc(map['startTime'] as String? ?? '');
    final segment = DateUtilsX.parseUtc(
        map['segmentStartedAt'] as String? ?? map['startTime'] as String? ?? '');
    return ActiveTimerState(
      sessionId: map['sessionId'] as String? ?? '',
      sessionType: SessionType.fromString(map['sessionType'] as String?),
      plannedDuration: (map['plannedDuration'] as num?)?.toInt() ?? 0,
      startTime: start,
      segmentStartedAt: segment,
      accumulatedElapsedSeconds:
          (map['accumulatedElapsedSeconds'] as num?)?.toInt() ?? 0,
      status: SessionStatus.fromString(map['status'] as String?),
      pauseTime: DateUtilsX.tryParseUtc(map['pauseTime'] as String?),
      presetId: map['presetId'] as String?,
    );
  }
}
