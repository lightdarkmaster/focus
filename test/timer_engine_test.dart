import 'package:flutter_test/flutter_test.dart';

import 'package:focus/features/timer/domain/active_timer_state.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/services/timer_engine.dart';

void main() {
  final start = DateTime.utc(2026, 3, 10, 9, 0, 0);

  ActiveTimerState running({
    int planned = 1500,
    DateTime? segmentStartedAt,
    int accumulated = 0,
  }) {
    return ActiveTimerState(
      sessionId: 'session-1',
      sessionType: SessionType.focus,
      plannedDuration: planned,
      startTime: start,
      segmentStartedAt: segmentStartedAt ?? start,
      accumulatedElapsedSeconds: accumulated,
      status: SessionStatus.running,
      presetId: 'system_classic_pomodoro',
    );
  }

  group('TimerEngine.snapshot', () {
    test('counts down from timestamp rather than tick count', () {
      final snap = TimerEngine.snapshot(
        running(),
        start.add(const Duration(seconds: 40)),
      );
      expect(snap.elapsedSeconds, 40);
      expect(snap.remainingSeconds, 1460);
      expect(snap.progress, closeTo(40 / 1500, 0.0001));
      expect(snap.isComplete, false);
      expect(snap.expectedCompletion, start.add(const Duration(seconds: 1500)));
    });

    test('treats a long absence as complete and clamps progress', () {
      final snap = TimerEngine.snapshot(
        running(),
        start.add(const Duration(hours: 3)),
      );
      expect(snap.elapsedSeconds, 1500);
      expect(snap.remainingSeconds, 0);
      expect(snap.progress, 1.0);
      expect(snap.isComplete, isTrue);
    });

    test('excludes paused time from elapsed and expected completion', () {
      final active = running(planned: 600, segmentStartedAt: start);
      final paused = TimerEngine.pause(
        active,
        start.add(const Duration(seconds: 120)),
      );
      expect(paused.status, SessionStatus.paused);
      expect(paused.accumulatedElapsedSeconds, 120);
      expect(paused.pauseTime, start.add(const Duration(seconds: 120)));

      // Two hours pass while paused.
      final pausedSnap = TimerEngine.snapshot(
        paused,
        start.add(const Duration(hours: 2, seconds: 120)),
      );
      expect(pausedSnap.elapsedSeconds, 120);
      expect(pausedSnap.remainingSeconds, 480);

      final resumed = TimerEngine.resume(
        paused,
        start.add(const Duration(hours: 2, seconds: 120)),
      );
      expect(resumed.isRunning, isTrue);
      expect(resumed.pauseTime, isNull);
      expect(
        TimerEngine.snapshot(
          resumed,
          start.add(const Duration(hours: 2, seconds: 150)),
        ).elapsedSeconds,
        150,
      );
      expect(
        resumed.segmentStartedAt,
        start.add(const Duration(hours: 2, seconds: 120)),
      );
    });

    test('resume on a running timer is a no-op', () {
      final active = running();
      expect(TimerEngine.resume(active, start), same(active));
    });

    test('pause on a paused timer is a no-op', () {
      final active = running().copyWith(status: SessionStatus.paused);
      expect(TimerEngine.pause(active, start), same(active));
    });
  });

  group('TimerEngine.finalize', () {
    test(
      'completed session found after app restart uses exact planned end',
      () {
        final active = running(planned: 1500);
        final discoveredAt = start.add(const Duration(minutes: 45));
        final record = TimerEngine.finalize(
          active,
          discoveredAt,
          finalStatus: SessionStatus.completed,
        );
        expect(record.status, SessionStatus.completed);
        expect(record.completedDuration, 1500);
        expect(record.start, start);
        expect(record.end, start.add(const Duration(seconds: 1500)));
        expect(record.completionPercentage, 100.0);
      },
    );

    test('interrupted session credits only active focus seconds', () {
      final active = running(planned: 1500);
      final paused = TimerEngine.pause(
        active,
        start.add(const Duration(seconds: 300)),
      );
      final resumed = TimerEngine.resume(
        paused,
        start.add(const Duration(hours: 1)),
      );
      final record = TimerEngine.finalize(
        resumed,
        start.add(const Duration(hours: 1, seconds: 60)),
        finalStatus: SessionStatus.interrupted,
      );
      expect(record.status, SessionStatus.interrupted);
      expect(record.completedDuration, 360);
      expect(record.actualDuration, 360);
      expect(record.completionPercentage, closeTo(24.0, 0.01));
      expect(record.end, start.add(const Duration(hours: 1, seconds: 60)));
    });
  });
}
