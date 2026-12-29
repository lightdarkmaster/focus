import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/features/timer/data/active_timer_repository.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/active_timer_state.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

class _SlowCancelNotificationService extends FakeNotificationService {
  @override
  Future<void> cancel(int id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await super.cancel(id);
  }
}

void main() {
  setUpAll(initTestSqlite);

  test(
    'restores a running timer with accurate remaining time after restart',
    () async {
      final fileName =
          'restore_running_${DateTime.now().microsecondsSinceEpoch}.db';
      final now = DateTime.now().toUtc();
      final active = ActiveTimerState(
        sessionId: 'running-session',
        sessionType: SessionType.focus,
        plannedDuration: 1500,
        startTime: now.subtract(const Duration(seconds: 45)),
        segmentStartedAt: now.subtract(const Duration(seconds: 45)),
        accumulatedElapsedSeconds: 0,
        status: SessionStatus.running,
        presetId: AppConstants.presetClassicId,
      );

      final first = await createHarness(fileName: fileName);
      await first.container.read(sharedPreferencesProvider.future);
      await ActiveTimerRepository(first.db).save(active);
      await first
          .close(); // Simulate process death; database file stays intact.

      final second = await createHarness(fileName: fileName);
      addTearDown(second.dispose);
      await second.container.read(sharedPreferencesProvider.future);
      final controller = second.container.read(
        timerControllerProvider.notifier,
      );
      await controller.initialize();

      final state = second.container.read(timerControllerProvider);
      expect(state.initializing, isFalse);
      expect(state.active?.sessionId, 'running-session');
      // Setup can be slow on a busy machine, so allow for the time it took.
      final setupSeconds = DateTime.now().toUtc().difference(now).inSeconds;
      expect(state.remainingSeconds, closeTo(1455 - setupSeconds, 3));
      expect(state.isRunning, isTrue);
      expect(
        (second.container.read(
          notificationServiceProvider,
        ) as FakeNotificationService).calls,
        contains('schedule:${AppConstants.sessionCompletionNotificationId}'),
      );
      await second.db.close();
    },
  );

  test('completes a timer that expired while closed exactly once', () async {
    final fileName =
        'restore_completed_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now().toUtc();
    final active = ActiveTimerState(
      sessionId: 'expired-session',
      sessionType: SessionType.focus,
      plannedDuration: 1500,
      startTime: now.subtract(const Duration(minutes: 30)),
      segmentStartedAt: now.subtract(const Duration(minutes: 30)),
      accumulatedElapsedSeconds: 0,
      status: SessionStatus.running,
    );

    final first = await createHarness(fileName: fileName);
    await first.container.read(sharedPreferencesProvider.future);
    await ActiveTimerRepository(first.db).save(active);
    await first.close();

    final second = await createHarness(fileName: fileName);
    addTearDown(second.dispose);
    await second.container.read(sharedPreferencesProvider.future);
    final controller = second.container.read(timerControllerProvider.notifier);
    await controller.initialize();

    final state = second.container.read(timerControllerProvider);
    expect(state.initializing, isFalse);
    expect(state.hasActive, isFalse);
    expect(state.lastCompleted?.id, 'expired-session');
    expect(state.lastCompleted?.status, SessionStatus.completed);
    expect(state.lastCompleted?.completedDuration, 1500);
    expect(await ActiveTimerRepository(second.db).load(), isNull);

    final sessions = await TimerSessionRepository(second.db).getAll();
    expect(sessions.where((s) => s.id == 'expired-session'), hasLength(1));

    // A second recovery must not produce a duplicate history record.
    await controller.initialize();
    expect((await TimerSessionRepository(second.db).getAll()).length, 1);
    await second.db.close();
  });

  test('initialize runs restore/setup work only once', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    await harness.container.read(sharedPreferencesProvider.future);
    final notifications = harness.container.read(
      notificationServiceProvider,
    ) as FakeNotificationService;
    final controller = harness.container.read(timerControllerProvider.notifier);
    await controller.initialize();
    final setupCalls = notifications.calls
        .where((c) => c == 'initialize')
        .length;
    expect(setupCalls, 1);

    await controller.initialize();
    await controller.handleLifecycle(AppLifecycleState.resumed);
    expect(
      notifications.calls.where((c) => c == 'initialize').length,
      setupCalls,
    );
  });

  test('concurrent completion triggers finalize exactly once', () async {
    final notifications = _SlowCancelNotificationService();
    final harness = await createHarness(notifications: notifications);
    addTearDown(harness.dispose);
    await harness.container.read(sharedPreferencesProvider.future);
    await harness.container.read(appSettingsProvider.notifier).load();
    final controller = harness.container.read(timerControllerProvider.notifier);

    await controller.start(plannedSeconds: 1);
    await Future<void>.delayed(const Duration(milliseconds: 1050));
    // The ticker has started finalizing; simulate a lifecycle resume and
    // manual refresh landing in the same window.
    await Future.wait(<Future<void>>[
      controller.refresh(),
      controller.refresh(),
    ]);
    final deadline = DateTime.now().add(const Duration(seconds: 8));
    while (harness.container.read(timerControllerProvider).hasActive &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    expect(harness.container.read(appSettingsProvider).focusCycleCount, 1);
    expect(
      notifications.calls
          .where(
            (c) => c.startsWith(
              'show:${AppConstants.sessionCompletionNotificationId}',
            ),
          )
          .length,
      1,
    );
  });

  test('paused time is not counted after a restart', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    await harness.container.read(sharedPreferencesProvider.future);
    final now = DateTime.now().toUtc();
    final paused = ActiveTimerState(
      sessionId: 'paused-session',
      sessionType: SessionType.focus,
      plannedDuration: 1500,
      startTime: now.subtract(const Duration(hours: 2, seconds: 120)),
      segmentStartedAt: now.subtract(const Duration(hours: 2, seconds: 120)),
      accumulatedElapsedSeconds: 120,
      status: SessionStatus.paused,
      pauseTime: now.subtract(const Duration(hours: 2)),
    );
    await ActiveTimerRepository(harness.db).save(paused);
    await harness.db.reopen();

    final controller = harness.container.read(timerControllerProvider.notifier);
    await controller.initialize();
    final state = harness.container.read(timerControllerProvider);
    expect(state.active?.status, SessionStatus.paused);
    expect(state.remainingSeconds, 1380);

    await controller.resume();
    expect(harness.container.read(timerControllerProvider).isRunning, isTrue);
    expect(
      harness.container.read(timerControllerProvider).remainingSeconds,
      closeTo(1380, 2),
    );
  });
}
