import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';

enum SessionType {
  focus,
  shortBreak,
  longBreak,
  custom;

  String get label {
    switch (this) {
      case SessionType.focus:
        return 'Focus Session';
      case SessionType.shortBreak:
        return 'Short Break';
      case SessionType.longBreak:
        return 'Long Break';
      case SessionType.custom:
        return 'Custom Session';
    }
  }

  String get shortLabel {
    switch (this) {
      case SessionType.focus:
        return 'Focus';
      case SessionType.shortBreak:
        return 'Short Break';
      case SessionType.longBreak:
        return 'Long Break';
      case SessionType.custom:
        return 'Custom';
    }
  }

  bool get isFocus =>
      this == SessionType.focus ||
      this == SessionType.custom; // Custom sessions count as focus time.

  bool get isBreak =>
      this == SessionType.shortBreak || this == SessionType.longBreak;

  static SessionType fromString(String? value) {
    final raw = (value ?? '').trim();
    final normalized = raw
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll(' ', '');
    for (final type in values) {
      final name = type.name
          .toLowerCase()
          .replaceAll('_', '')
          .replaceAll(' ', '');
      final label = type.label
          .toLowerCase()
          .replaceAll('_', '')
          .replaceAll(' ', '');
      if (name == normalized || label == normalized) {
        return type;
      }
    }
    // Back-compat for explicit snake_case names.
    switch (raw.toLowerCase()) {
      case 'focus':
        return SessionType.focus;
      case 'short_break':
      case 'shortbreak':
        return SessionType.shortBreak;
      case 'long_break':
      case 'longbreak':
        return SessionType.longBreak;
      case 'custom':
        return SessionType.custom;
    }
    return SessionType.focus;
  }
}

enum SessionStatus {
  running,
  paused,
  completed,
  interrupted,
  cancelled;

  String get label {
    switch (this) {
      case SessionStatus.running:
        return 'In Progress';
      case SessionStatus.paused:
        return 'Paused';
      case SessionStatus.completed:
        return 'Completed';
      case SessionStatus.interrupted:
        return 'Interrupted';
      case SessionStatus.cancelled:
        return 'Cancelled';
    }
  }

  static SessionStatus fromString(String? value) {
    for (final status in values) {
      if (status.name == (value ?? '').toLowerCase()) return status;
    }
    return SessionStatus.interrupted;
  }
}

/// A persisted record in `timer_sessions`.
class TimerSession {
  const TimerSession({
    required this.id,
    required this.sessionType,
    required this.start,
    required this.end,
    required this.plannedDuration,
    required this.actualDuration,
    required this.completedDuration,
    required this.status,
    required this.completionPercentage,
    required this.createdAt,
    required this.updatedAt,
    this.presetId,
    this.noteId,
    this.manuallyAdjusted = false,
  });

  final String id;
  final SessionType sessionType;
  final String? presetId;
  final DateTime start; // UTC
  final DateTime? end; // UTC
  final int plannedDuration; // seconds
  final int actualDuration; // seconds of wall-clock running time
  final int completedDuration; // seconds credited (excludes paused time)
  final SessionStatus status;
  final double completionPercentage;
  final String? noteId;
  final bool manuallyAdjusted;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime? get localStart => start.toLocal();
  DateTime? get localEnd => end?.toLocal();

  bool get countsTowardFocus =>
      sessionType.isFocus &&
      (status == SessionStatus.completed ||
          status == SessionStatus.interrupted);

  bool get countsTowardBreak =>
      sessionType.isBreak &&
      (status == SessionStatus.completed ||
          status == SessionStatus.interrupted);

  /// Returns a copy with manually adjusted metadata and recalculated
  /// completion percentage when duration fields change.
  TimerSession copyWith({
    SessionType? sessionType,
    String? presetId,
    bool clearPresetId = false,
    DateTime? start,
    DateTime? end,
    int? plannedDuration,
    int? actualDuration,
    int? completedDuration,
    SessionStatus? status,
    String? noteId,
    bool? manuallyAdjusted,
    DateTime? updatedAt,
  }) {
    final nextPlanned = plannedDuration ?? this.plannedDuration;
    final nextCompleted = completedDuration ?? this.completedDuration;
    final nextStatus = status ?? this.status;
    final percentage = nextStatus == SessionStatus.completed
        ? 100.0
        : DurationUtilsX.percentage(nextCompleted, nextPlanned);
    final durationChanged =
        plannedDuration != null ||
        actualDuration != null ||
        completedDuration != null ||
        status != null;

    return TimerSession(
      id: id,
      sessionType: sessionType ?? this.sessionType,
      presetId: clearPresetId ? null : (presetId ?? this.presetId),
      start: start ?? this.start,
      end: end ?? this.end,
      plannedDuration: nextPlanned,
      actualDuration: actualDuration ?? this.actualDuration,
      completedDuration: nextCompleted,
      status: nextStatus,
      completionPercentage: percentage,
      noteId: noteId ?? this.noteId,
      manuallyAdjusted:
          manuallyAdjusted ?? (this.manuallyAdjusted || durationChanged),
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'session_type': sessionType.name,
    'preset_id': presetId,
    'start_time': DateUtilsX.utcIso(start),
    'end_time': end == null ? null : DateUtilsX.utcIso(end!),
    'planned_duration': plannedDuration,
    'actual_duration': actualDuration,
    'completed_duration': completedDuration,
    'status': status.name,
    'completion_percentage': completionPercentage,
    'manually_adjusted': manuallyAdjusted ? 1 : 0,
    'created_at': DateUtilsX.utcIso(createdAt),
    'updated_at': DateUtilsX.utcIso(updatedAt),
  };

  factory TimerSession.fromMap(Map<String, Object?> map) {
    final planned = (map['planned_duration'] as num?)?.toInt() ?? 0;
    final actual = (map['actual_duration'] as num?)?.toInt() ?? 0;
    final completed = map['completed_duration'] != null
        ? (map['completed_duration'] as num).toInt()
        : (actual < planned ? actual : planned);
    final status = SessionStatus.fromString(map['status'] as String?);
    return TimerSession(
      id: map['id'] as String? ?? '',
      sessionType: SessionType.fromString(map['session_type'] as String?),
      presetId: map['preset_id'] as String?,
      start: DateUtilsX.parseUtc(
        map['start_time'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      end: DateUtilsX.tryParseUtc(map['end_time'] as String?),
      plannedDuration: planned,
      actualDuration: actual,
      completedDuration: completed,
      status: status,
      completionPercentage: map['completion_percentage'] != null
          ? (map['completion_percentage'] as num).toDouble().clamp(0.0, 100.0)
          : (status == SessionStatus.completed
                ? 100.0
                : DurationUtilsX.percentage(completed, planned)),
      noteId: map['note_id'] as String?,
      manuallyAdjusted: (map['manually_adjusted'] as num?)?.toInt() == 1,
      createdAt: DateUtilsX.parseUtc(
        map['created_at'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      updatedAt: DateUtilsX.parseUtc(
        map['updated_at'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}
