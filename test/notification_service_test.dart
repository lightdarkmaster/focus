import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:focus/core/services/notification_service.dart';

class _FailingSchedulePlugin extends Fake
    implements FlutterLocalNotificationsPlugin {
  int scheduleAttempts = 0;
  int immediateShows = 0;

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async => true;

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => null;

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    scheduleAttempts++;
    throw StateError('scheduling unavailable');
  }

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    immediateShows++;
  }
}

void main() {
  test(
    'failed scheduling does not immediately fire a completion alert',
    () async {
      final plugin = _FailingSchedulePlugin();
      final service = NotificationService(plugin: plugin);
      await service.initialize();

      await service.scheduleCompletion(
        id: 7,
        completionTime: DateTime.now().add(const Duration(minutes: 25)),
        title: 'Focus complete',
        body: 'Your candle has burned down.',
      );

      expect(plugin.scheduleAttempts, 1);
      expect(plugin.immediateShows, 0);
    },
  );
}
