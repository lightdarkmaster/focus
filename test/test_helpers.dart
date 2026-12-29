import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import 'package:focus/core/database/app_database.dart';
import 'package:focus/core/services/notification_service.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/providers/app_providers.dart';

/// Initializes the FFI SQLite backend for VM-based tests.
void initTestSqlite() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// A real SQLite database plus a Riverpod container wired to it.
class TestHarness {
  TestHarness(this.db, this.container);

  final AppDatabase db;
  final ProviderContainer container;

  /// Closes the container and database but keeps the DB file on disk.
  /// Use this to simulate process death / restart.
  Future<void> close() async {
    container.dispose();
    await db.close();
  }

  Future<void> dispose() async {
    await close();
    await deleteFile();
  }

  Future<void> deleteFile() async {
    final path = p.join(
      await databaseFactoryFfi.getDatabasesPath(),
      db.fileName,
    );
    await databaseFactoryFfi.deleteDatabase(path);
  }
}

/// Creates an isolated test database, mock preferences, and a no-op
/// notification service so tests never touch platform channels.
Future<TestHarness> createHarness({
  String? fileName,
  NotificationService? notifications,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final db = AppDatabase(fileName: fileName ?? 'test_${const Uuid().v4()}.db');
  await db.database;
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      notificationServiceProvider.overrideWithValue(
        notifications ?? FakeNotificationService(),
      ),
    ],
  );
  return TestHarness(db, container);
}

/// Test double that records notification calls without platform channels.
class FakeNotificationService extends NotificationService {
  final List<String> calls = <String>[];
  bool permission = true;

  @override
  Future<void> initialize() async {
    calls.add('initialize');
  }

  @override
  Future<bool> requestPermission() async {
    calls.add('requestPermission');
    return permission;
  }

  @override
  Future<void> show(
    int id, {
    required String title,
    required String body,
    bool sound = true,
    bool vibration = true,
  }) async {
    calls.add('show:$id:$title');
  }

  @override
  Future<void> scheduleCompletion({
    required int id,
    required DateTime completionTime,
    required String title,
    required String body,
    bool sound = true,
    bool vibration = true,
  }) async {
    calls.add('schedule:$id');
  }

  @override
  Future<void> cancel(int id) async {
    calls.add('cancel:$id');
  }

  @override
  Future<void> cancelAll() async {
    calls.add('cancelAll');
  }

  @override
  Future<void> vibrate() async {
    calls.add('vibrate');
  }
}

/// Builds a deterministic history record for analytics and repository tests.
TimerSession sampleSession({
  required String id,
  DateTime? start,
  SessionType type = SessionType.focus,
  SessionStatus status = SessionStatus.completed,
  int planned = 1500,
  int completed = 1500,
}) {
  final at = (start ?? DateTime.now()).toUtc();
  return TimerSession(
    id: id,
    sessionType: type,
    start: at,
    end: at.add(Duration(seconds: completed)),
    plannedDuration: planned,
    actualDuration: completed,
    completedDuration: completed,
    status: status,
    completionPercentage: planned == 0 ? 0 : (completed / planned) * 100,
    createdAt: at,
    updatedAt: at,
  );
}
