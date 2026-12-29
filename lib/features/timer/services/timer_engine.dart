import 'package:focus/features/timer/domain/active_timer_state.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

/// Immutable snapshot of a timer at a given instant.
class TimerSnapshot {
  const TimerSnapshot({
    required this.elapsedSeconds,
    required this.remainingSeconds,
    required this.progress,
    required this.isComplete,
    required this.expectedCompletion,
  });

  final int elapsedSeconds;
  final int remainingSeconds;
  final double progress; // 0..1
  final bool isComplete;
  final DateTime expectedCompletion; // UTC
}

/// Pure, timestamp-based timer calculations. Kept separate from UI and
/// persistence so it can be unit-tested with deterministic clocks.
abstract final class TimerEngine {
  static TimerSnapshot snapshot(ActiveTimerState state, DateTime now) {
    final planned = state.plannedDuration < 0 ? 0 : state.plannedDuration;
    final currentSegmentSeconds = state.isRunning
        ? now.difference(state.segmentStartedAt).inSeconds.clamp(0, 1 << 30)
        : 0;
    final elapsed = state.accumulatedElapsedSeconds + currentSegmentSeconds;
    final clampedElapsed = elapsed < 0
        ? 0
        : (elapsed > planned ? planned : elapsed);
    final remaining = planned - clampedElapsed;
    final expectedCompletion = state.isRunning
        ? state.segmentStartedAt.add(
            Duration(seconds: planned - state.accumulatedElapsedSeconds),
          )
        : now.toUtc().add(Duration(seconds: remaining));

    return TimerSnapshot(
      elapsedSeconds: clampedElapsed,
      remainingSeconds: remaining,
      progress: planned == 0 ? 1.0 : (clampedElapsed / planned).clamp(0.0, 1.0),
      isComplete: remaining <= 0,
      expectedCompletion: expectedCompletion.toUtc(),
    );
  }

  /// Freezes elapsed running time into [accumulatedElapsedSeconds].
  static ActiveTimerState pause(ActiveTimerState state, DateTime now) {
    if (!state.isRunning) return state;
    final snap = snapshot(state, now);
    return state.copyWith(
      accumulatedElapsedSeconds: snap.elapsedSeconds,
      status: SessionStatus.paused,
      pauseTime: now.toUtc(),
    );
  }

  /// Starts a fresh running segment without counting paused time.
  static ActiveTimerState resume(ActiveTimerState state, DateTime now) {
    if (state.isRunning) return state;
    return state.copyWith(
      status: SessionStatus.running,
      segmentStartedAt: now.toUtc(),
      clearPauseTime: true,
    );
  }

  /// Builds the history record for a finished or stopped session.
  /// Paused intervals are never counted toward [completedDuration].
  static TimerSession finalize(
    ActiveTimerState state,
    DateTime now, {
    required SessionStatus finalStatus,
    DateTime? createdAt,
    String? noteId,
    bool manuallyAdjusted = false,
  }) {
    final snap = snapshot(state, now);
    final isCompleted = finalStatus == SessionStatus.completed;
    // For a completed session that finished while the app was closed, use the
    // exact planned completion instant instead of the later discovery time.
    final effectiveEnd = snap.isComplete && state.isRunning
        ? snap.expectedCompletion
        : now.toUtc();
    final completed = isCompleted
        ? state.plannedDuration
        : (snap.elapsedSeconds < state.plannedDuration
              ? snap.elapsedSeconds
              : state.plannedDuration);
    final created = createdAt ?? state.startTime;
    return TimerSession(
      id: state.sessionId,
      sessionType: state.sessionType,
      presetId: state.presetId,
      start: state.startTime.toUtc(),
      end: effectiveEnd.toUtc(),
      plannedDuration: state.plannedDuration,
      actualDuration: snap.elapsedSeconds,
      completedDuration: completed,
      status: finalStatus,
      completionPercentage: isCompleted
          ? 100.0
          : DurationPercentage.of(completed, state.plannedDuration),
      noteId: noteId,
      manuallyAdjusted: manuallyAdjusted,
      createdAt: created.toUtc(),
      updatedAt: now.toUtc(),
    );
  }
}

/// Small helper avoiding a circular import with duration utils.
abstract final class DurationPercentage {
  static double of(int part, int total) {
    if (total <= 0) return 0;
    return (part / total * 100).clamp(0.0, 100.0);
  }
}
