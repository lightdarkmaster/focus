import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleState;
import 'package:uuid/uuid.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/services/notification_service.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/analytics/presentation/analytics_providers.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/timer/data/active_timer_repository.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/active_timer_state.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/services/timer_engine.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/shared/providers/app_providers.dart';

class TimerUiState {
  const TimerUiState({
    this.active,
    this.snapshot,
    this.lastCompleted,
    this.initializing = true,
    this.error,
  });

  final ActiveTimerState? active;
  final TimerSnapshot? snapshot;
  final TimerSession? lastCompleted;
  final bool initializing;
  final Object? error;

  int get remainingSeconds => snapshot?.remainingSeconds ?? 0;
  double get progress => snapshot?.progress ?? 0;
  bool get isRunning => active?.isRunning ?? false;
  bool get hasActive => active != null;
  SessionType get sessionType => active?.sessionType ?? SessionType.focus;

  TimerUiState copyWith({
    ActiveTimerState? active,
    bool clearActive = false,
    TimerSnapshot? snapshot,
    bool clearSnapshot = false,
    TimerSession? lastCompleted,
    bool clearLastCompleted = false,
    bool? initializing,
    Object? error,
    bool clearError = false,
  }) {
    return TimerUiState(
      active: clearActive ? null : (active ?? this.active),
      snapshot: clearSnapshot ? null : (snapshot ?? this.snapshot),
      lastCompleted: clearLastCompleted
          ? null
          : (lastCompleted ?? this.lastCompleted),
      initializing: initializing ?? this.initializing,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Orchestrates timestamp-based timing, persistence, notifications, and
/// lifecycle recovery. All duration math lives in [TimerEngine].
class TimerController extends Notifier<TimerUiState> {
  Timer? _ticker;
  bool _initialized = false;
  bool _starting = false;
  String? _finishingSessionId;
  Future<void>? _initFuture;

  @override
  TimerUiState build() {
    ref.onDispose(() {
      _ticker?.cancel();
      _ticker = null;
    });
    Future<void>.microtask(initialize);
    return const TimerUiState();
  }

  ActiveTimerRepository get _activeRepo =>
      ref.read(activeTimerRepositoryProvider);
  TimerSessionRepository get _sessionRepo =>
      ref.read(sessionRepositoryProvider);
  NotificationService get _notifications =>
      ref.read(notificationServiceProvider);
  AppSettings get _settings => ref.read(appSettingsProvider);
  DateTime get _now => DateTime.now().toUtc();

  Future<void> initialize() async {
    if (_initialized) return;
    final inFlight = _initFuture;
    if (inFlight != null) return inFlight;

    final future = _initializeInternal();
    _initFuture = future;
    try {
      await future;
    } finally {
      if (identical(_initFuture, future)) _initFuture = null;
    }
  }

  Future<void> _initializeInternal() async {
    try {
      await ref.read(appSettingsProvider.notifier).load();
      await _notifications.initialize();
      final restored = await _activeRepo.load();
      if (restored == null) {
        state = state.copyWith(
          initializing: false,
          clearActive: true,
          clearSnapshot: true,
          clearError: true,
        );
        _initialized = true;
        return;
      }

      final now = _now;
      final snap = TimerEngine.snapshot(restored, now);
      if (snap.isComplete) {
        // The timer reached zero while the app was closed or backgrounded.
        // Finalize exactly once using the persisted session ID.
        await _notifications.cancel(
          AppConstants.sessionCompletionNotificationId,
        );
        await _finish(restored, now, SessionStatus.completed);
        _initialized = true;
        return;
      }

      state = state.copyWith(
        active: restored,
        snapshot: snap,
        initializing: false,
        clearError: true,
      );
      if (restored.isRunning) {
        _startTicker();
        await _scheduleCompletion(restored, snap);
      }
      _initialized = true;
    } catch (error) {
      state = state.copyWith(initializing: false, error: error);
    }
  }

  /// Starts a new session, or resumes a paused one.
  Future<void> start({
    SessionType? type,
    int? plannedSeconds,
    String? presetId,
  }) async {
    final existing = state.active;
    if (existing != null) {
      if (!existing.isRunning) {
        await resume();
      }
      return;
    }
    // Guards against a double tap creating two sessions.
    if (_starting) return;
    _starting = true;
    try {
      await _startNew(type, plannedSeconds, presetId);
    } finally {
      _starting = false;
    }
  }

  Future<void> _startNew(
    SessionType? type,
    int? plannedSeconds,
    String? presetId,
  ) async {
    final now = _now;
    final settings = _settings;
    final sessionType = type ?? SessionType.focus;
    final duration = plannedSeconds ?? _durationFor(sessionType, settings);
    if (duration <= 0) return;

    await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
    final active = ActiveTimerState(
      sessionId: const Uuid().v4(),
      sessionType: sessionType,
      plannedDuration: duration,
      startTime: now,
      segmentStartedAt: now,
      accumulatedElapsedSeconds: 0,
      status: SessionStatus.running,
      presetId: presetId ?? settings.defaultPresetId,
    );
    await _activeRepo.save(active);
    final snap = TimerEngine.snapshot(active, now);
    state = state.copyWith(
      active: active,
      snapshot: snap,
      clearLastCompleted: true,
      clearError: true,
    );
    _startTicker();
    await _scheduleCompletion(active, snap);
  }

  Future<void> pause() async {
    final active = state.active;
    if (active == null || !active.isRunning) return;
    final now = _now;
    final paused = TimerEngine.pause(active, now);
    await _activeRepo.save(paused);
    await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
    _stopTicker();
    state = state.copyWith(
      active: paused,
      snapshot: TimerEngine.snapshot(paused, now),
    );
  }

  Future<void> resume() async {
    final active = state.active;
    if (active == null || active.isRunning) return;
    final now = _now;
    final resumed = TimerEngine.resume(active, now);
    await _activeRepo.save(resumed);
    final snap = TimerEngine.snapshot(resumed, now);
    state = state.copyWith(active: resumed, snapshot: snap);
    _startTicker();
    await _scheduleCompletion(resumed, snap);
  }

  /// Resets the active timer. Elapsed focus time is preserved as an
  /// interrupted history entry; zero-length sessions are discarded.
  Future<void> reset() async {
    final active = state.active;
    if (active == null) return;
    await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
    _stopTicker();
    final now = _now;
    final elapsed = TimerEngine.snapshot(active, now).elapsedSeconds;
    if (elapsed > 0) {
      final record = TimerEngine.finalize(
        active,
        now,
        finalStatus: SessionStatus.interrupted,
      );
      await _sessionRepo.save(record);
      ref.invalidate(sessionHistoryProvider);
    }
    await _activeRepo.clear();
    state = state.copyWith(
      clearActive: true,
      clearSnapshot: true,
      clearLastCompleted: true,
    );
    ref.invalidate(dailyTotalsProvider);
    ref.invalidate(productivityStatsProvider);
  }

  /// Drops the active timer without recording it, used when wiping all data.
  Future<void> discard() async {
    _stopTicker();
    await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
    await _activeRepo.clear();
    state = state.copyWith(
      clearActive: true,
      clearSnapshot: true,
      clearLastCompleted: true,
    );
  }

  /// Ends the current session and advances to the next stage of the cycle.
  Future<void> skip() async {
    final active = state.active;
    final now = _now;
    final nextType = active == null
        ? SessionType.focus
        : _nextSessionType(active.sessionType, _settings);

    if (active != null) {
      await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
      _stopTicker();
      final elapsed = TimerEngine.snapshot(active, now).elapsedSeconds;
      if (elapsed > 0) {
        final record = TimerEngine.finalize(
          active,
          now,
          finalStatus: SessionStatus.interrupted,
        );
        await _sessionRepo.save(record);
        ref.invalidate(sessionHistoryProvider);
      }
      await _activeRepo.clear();
    }
    state = state.copyWith(
      clearActive: true,
      clearSnapshot: true,
      clearLastCompleted: true,
    );
    await start(type: nextType);
    ref.invalidate(dailyTotalsProvider);
    ref.invalidate(productivityStatsProvider);
  }

  /// Recalculates remaining time after the app returns to the foreground.
  Future<void> handleLifecycle(AppLifecycleState lifecycle) async {
    if (lifecycle != AppLifecycleState.resumed &&
        lifecycle != AppLifecycleState.inactive) {
      return;
    }
    final active = state.active;
    if (active == null) {
      await initialize();
      return;
    }
    final now = _now;
    final snap = TimerEngine.snapshot(active, now);
    if (snap.isComplete && active.isRunning) {
      await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
      await _finish(active, now, SessionStatus.completed);
      return;
    }
    state = state.copyWith(active: active, snapshot: snap);
    if (active.isRunning) {
      _startTicker();
      await _scheduleCompletion(active, snap);
    }
  }

  /// Re-evaluates the active timer, including completion while backgrounded.
  Future<void> refresh() => handleLifecycle(AppLifecycleState.resumed);

  /// Single source of truth for the next stage in the focus/break cycle.
  /// Used by both auto-start and the completion screen.
  SessionType nextSessionType(SessionType current) =>
      _nextSessionType(current, _settings);

  Future<void> dismissCompletion() async {
    state = state.copyWith(clearLastCompleted: true);
  }

  Future<void> _handleTick() async {
    final active = state.active;
    if (active == null || !active.isRunning) {
      _stopTicker();
      return;
    }
    final now = _now;
    final snap = TimerEngine.snapshot(active, now);
    if (snap.isComplete) {
      await _finish(active, now, SessionStatus.completed);
      return;
    }
    state = state.copyWith(snapshot: snap);
  }

  Future<void> _finish(
    ActiveTimerState active,
    DateTime now,
    SessionStatus finalStatus,
  ) async {
    // The ticker and lifecycle callbacks can both observe the same completion.
    if (_finishingSessionId == active.sessionId) return;
    _finishingSessionId = active.sessionId;
    _stopTicker();
    await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
    final record = TimerEngine.finalize(active, now, finalStatus: finalStatus);
    await _sessionRepo.save(record);
    await _activeRepo.clear();

    var settings = _settings;
    if (finalStatus == SessionStatus.completed && active.sessionType.isFocus) {
      settings = await ref
          .read(appSettingsProvider.notifier)
          .patch((s) => s.copyWith(focusCycleCount: s.focusCycleCount + 1));
    }

    state = state.copyWith(
      clearActive: true,
      clearSnapshot: true,
      lastCompleted: finalStatus == SessionStatus.completed ? record : null,
    );

    ref.invalidate(sessionHistoryProvider);
    ref.invalidate(dailyTotalsProvider);
    ref.invalidate(productivityStatsProvider);

    if (finalStatus == SessionStatus.completed) {
      await _notifyCompletion(record, settings);
      final nextType = _nextSessionType(active.sessionType, settings);
      final shouldAutoStart = nextType.isBreak
          ? settings.autoStartBreaks
          : settings.autoStartFocus;
      if (shouldAutoStart) {
        await start(type: nextType);
      }
    }
  }

  Future<void> _notifyCompletion(
    TimerSession record,
    AppSettings settings,
  ) async {
    if (settings.notificationsEnabled && settings.completionNotifications) {
      await _notifications.show(
        AppConstants.sessionCompletionNotificationId,
        title: '${record.sessionType.shortLabel} complete',
        body: 'Well done. Take a moment to breathe.',
        sound: settings.soundEffects,
        vibration: settings.vibration,
      );
    } else if (settings.vibration) {
      await _notifications.vibrate();
    }

    if (!settings.dailyGoalNotifications) return;
    final todayKey = DateUtilsX.dateKey(DateTime.now());
    if (settings.goalNotifiedOn == todayKey) return;
    final today = await _sessionRepo.getDailySummary(DateTime.now());
    if (today.focusSeconds >= settings.dailyFocusGoalSeconds) {
      await _notifications.show(
        AppConstants.goalReachedNotificationId,
        title: 'Daily focus goal reached',
        body: 'You lit the whole candle today. Beautiful work.',
        sound: settings.soundEffects,
        vibration: settings.vibration,
      );
      await ref
          .read(appSettingsProvider.notifier)
          .patch((s) => s.copyWith(goalNotifiedOn: todayKey));
    }
  }

  Future<void> _scheduleCompletion(
    ActiveTimerState active,
    TimerSnapshot snap,
  ) async {
    final settings = _settings;
    if (!settings.notificationsEnabled || !settings.completionNotifications) {
      await _notifications.cancel(AppConstants.sessionCompletionNotificationId);
      return;
    }
    await _notifications.scheduleCompletion(
      id: AppConstants.sessionCompletionNotificationId,
      completionTime: snap.expectedCompletion,
      title: '${active.sessionType.shortLabel} complete',
      body: 'Your candle has burned down. Time for a pause.',
      sound: settings.soundEffects,
      vibration: settings.vibration,
    );
  }

  int _durationFor(SessionType type, AppSettings settings) {
    switch (type) {
      case SessionType.focus:
      case SessionType.custom:
        return settings.focusDurationMinutes * 60;
      case SessionType.shortBreak:
        return settings.shortBreakDurationMinutes * 60;
      case SessionType.longBreak:
        return settings.longBreakDurationMinutes * 60;
    }
  }

  SessionType _nextSessionType(SessionType current, AppSettings settings) {
    if (current.isFocus) {
      final shouldLongBreak =
          (settings.focusCycleCount % settings.longBreakInterval) == 0 &&
          settings.focusCycleCount > 0;
      return shouldLongBreak ? SessionType.longBreak : SessionType.shortBreak;
    }
    return SessionType.focus;
  }

  void _startTicker() {
    if (_ticker != null && _ticker!.isActive) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_handleTick());
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}

final timerControllerProvider = NotifierProvider<TimerController, TimerUiState>(
  TimerController.new,
);
