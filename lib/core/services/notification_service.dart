import 'dart:io' show Platform;
import 'dart:typed_data' show Int64List;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:focus/core/constants/app_constants.dart';

/// Wraps local notifications with graceful degradation on unsupported or
/// restricted platforms (no permissions, background execution limits).
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _permissionsGranted = false;
  bool _exactAlarmRequested = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    try {
      final identifier = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(identifier.identifier));
    } catch (_) {
      // Keep tz.local (UTC) as a safe fallback.
    }

    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );

    try {
      await _plugin.initialize(
        settings: InitializationSettings(
          android: androidSettings,
          iOS: darwinSettings,
          macOS: darwinSettings,
        ),
      );
      _permissionsGranted = await _requestPermissions();
      _initialized = true;
    } catch (_) {
      // Notifications are optional; the timer still works offline.
    }
  }

  Future<bool> _requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (Platform.isIOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(
              alert: true,
              sound: true,
              badge: true,
            ) ??
            false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  bool get canSchedule => _initialized && _permissionsGranted;

  /// Requests notification permission on demand and updates [canSchedule].
  Future<bool> requestPermission() async {
    if (!_initialized) await initialize();
    _permissionsGranted = await _requestPermissions();
    return _permissionsGranted;
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<void> show(
    int id, {
    required String title,
    required String body,
    bool sound = true,
    bool vibration = true,
  }) async {
    if (!_initialized) await initialize();
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'candle_focus_sessions',
            'Focus Sessions',
            channelDescription: 'Timer completion and daily goal reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: sound,
            enableVibration: vibration,
            vibrationPattern: vibration
                ? Int64List.fromList(<int>[0, 180, 120, 180])
                : null,
            icon: '@drawable/ic_notification',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: sound,
            presentBadge: false,
          ),
        ),
      );
    } catch (_) {
      // Ignore notification failures rather than disrupting the timer.
    }
  }

  /// Schedules a completion alert at the exact wall-clock finish time so it
  /// can fire even while the app is backgrounded (subject to OS limits).
  Future<void> scheduleCompletion({
    required int id,
    required DateTime completionTime,
    required String title,
    required String body,
    bool sound = true,
    bool vibration = true,
  }) async {
    if (!_initialized) await initialize();
    if (!canSchedule) return;
    final scheduled = tz.TZDateTime.from(completionTime.toLocal(), tz.local);
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return;

    var scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null &&
          !(await android.canScheduleExactNotifications() ?? false)) {
        // This opens a system settings page, so only ask once per launch.
        if (!_exactAlarmRequested) {
          _exactAlarmRequested = true;
          await android.requestExactAlarmsPermission();
        }
        scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    } catch (_) {
      scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    }

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'candle_focus_sessions',
            'Focus Sessions',
            channelDescription: 'Timer completion and daily goal reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: sound,
            enableVibration: vibration,
            icon: '@drawable/ic_notification',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: sound,
          ),
        ),
        androidScheduleMode: scheduleMode,
        payload: 'session_completion',
      );
    } catch (_) {
      // Scheduling can fail when the OS restricts exact alarms. Do not fall
      // back to showing a "complete" alert immediately: the in-app timer
      // still finishes and notifies when it reaches zero.
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  Future<void> dismissGoalNotification() async {
    await cancel(AppConstants.goalReachedNotificationId);
  }

  Future<void> vibrate() async {
    try {
      await HapticFeedback.vibrate();
    } catch (_) {}
  }
}
