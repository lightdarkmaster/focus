import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/services/export_service.dart';
import 'package:focus/features/analytics/domain/productivity_service.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/features/settings/data/settings_repository.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initTestSqlite);

  test('clearing optional settings removes stale database keys', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final repo = SettingsRepository(harness.db);

    await repo.save(
      const AppSettings(
        customAccentColorValue: 0xFF4A90B8,
        goalNotifiedOn: '2026-12-29',
      ),
    );
    expect((await repo.load()).customAccentColorValue, 0xFF4A90B8);
    expect((await repo.load()).goalNotifiedOn, '2026-12-29');

    await repo.save(
      const AppSettings().copyWith(
        clearCustomAccentColor: true,
        clearGoalNotifiedOn: true,
      ),
    );
    final reloaded = await repo.load();
    expect(reloaded.customAccentColorValue, isNull);
    expect(reloaded.goalNotifiedOn, isNull);
  });

  test('importing a backup with boolean flags accepts notes', () {
    final note = NotesRepository.parseImported(<String, Object?>{
      'id': 'bool-note',
      'title': 'Boolean flags',
      'content': 'Body',
      'category': 'Work',
      'is_favorite': true,
      'is_archived': false,
      'session_id': null,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    expect(note.isFavorite, isTrue);
    expect(note.isArchived, isFalse);
  });

  test('replacing duplicate sessions keeps notes attached to them', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final notes = NotesRepository(harness.db);
    final sessions = TimerSessionRepository(harness.db);
    final service = ExportService(harness.db);
    final start = DateTime.utc(2026, 12, 29, 10);

    await sessions.save(
      sampleSession(id: 'shared', start: start, completed: 1200),
    );
    await notes.create(
      Note(
        id: 'keep-me',
        title: 'Keep me',
        content: 'Attached to the existing session',
        category: NoteCategory.work,
        isFavorite: false,
        isArchived: false,
        sessionId: 'shared',
        createdAt: start,
        updatedAt: start,
      ),
    );

    final backup = jsonEncode(<String, Object?>{
      'format': 'candle_focus_backup',
      'version': 1,
      'sessions': <Object?>[
        sampleSession(id: 'shared', start: start, completed: 600).toMap(),
      ],
      'notes': <Object?>[],
      'presets': <Object?>[],
    });

    await service.importJson(backup, replaceExisting: true);

    final session = await sessions.getById('shared');
    expect(session?.completedDuration, 600);
    final note = await notes.getById('keep-me');
    expect(note?.sessionId, 'shared');
  });

  test(
    'replacing duplicate presets keeps sessions that reference them',
    () async {
      final harness = await createHarness();
      addTearDown(harness.dispose);
      final sessions = TimerSessionRepository(harness.db);
      final service = ExportService(harness.db);
      final start = DateTime.utc(2026, 12, 29, 10);
      final now = start.toIso8601String();

      final preset = TimerPreset(
        id: 'custom-preset',
        name: 'Custom',
        focusDuration: 30,
        shortBreakDuration: 5,
        longBreakDuration: 15,
        longBreakInterval: 4,
        isDefault: false,
        isSystem: false,
        createdAt: start,
        updatedAt: start,
      );
      await harness.db.insert('timer_presets', preset.toMap());
      await harness.db.insert('timer_sessions', <String, Object?>{
        ...sampleSession(id: 'other-session', start: start).toMap(),
        'preset_id': preset.id,
      });

      final updatedPreset = preset.copyWith(name: 'Renamed');
      final backup = jsonEncode(<String, Object?>{
        'format': 'candle_focus_backup',
        'version': 1,
        'sessions': <Object?>[],
        'notes': <Object?>[],
        'presets': <Object?>[updatedPreset.toMap()],
        'exportedAt': now,
      });

      await service.importJson(backup, replaceExisting: true);

      final stored = await harness.db.query(
        'timer_presets',
        where: 'id = ?',
        whereArgs: <Object?>[preset.id],
      );
      expect(stored.single['name'], 'Renamed');
      final session = await sessions.getById('other-session');
      expect(session?.presetId, preset.id);
    },
  );

  test('malformed backup fields are reported as format errors', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final service = ExportService(harness.db);

    for (final payload in <Map<String, Object?>>[
      <String, Object?>{'format': 'candle_focus_backup', 'version': 'one'},
      <String, Object?>{
        'format': 'candle_focus_backup',
        'version': 1,
        'notes': 'not-a-list',
      },
      <String, Object?>{
        'format': 'candle_focus_backup',
        'version': 1,
        'sessions': <Object?>[
          <String, Object?>{'id': 'bad', 'planned_duration': 'oops'},
        ],
      },
    ]) {
      await expectLater(
        service.importJson(jsonEncode(payload)),
        throwsFormatException,
      );
    }
  });

  test('average focus duration excludes interrupted sessions', () {
    final now = DateTime(2026, 12, 29, 12);
    final stats = ProductivityService.compute(<TimerSession>[
      sampleSession(
        id: 'done',
        start: now.subtract(const Duration(hours: 2)),
        completed: 1500,
      ),
      sampleSession(
        id: 'interrupted',
        start: now.subtract(const Duration(hours: 1)),
        status: SessionStatus.interrupted,
        completed: 600,
      ),
    ], now: now);

    expect(stats.totalFocusSeconds, 2100);
    expect(stats.completedFocusSessions, 1);
    expect(stats.averageFocusDuration, 1500);
  });

  test('recalculating daily statistics uses persisted metrics', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final sessions = TimerSessionRepository(harness.db);
    final day = DateTime(2026, 12, 29, 12);
    await sessions.save(
      sampleSession(id: 'focus-day', start: day, completed: 900),
    );
    final summary = await sessions.recalculateStatisticsForDay(day);
    expect(summary.focusSeconds, 900);
    expect(summary.completedSessions, 1);
  });

  test('rapid double start creates and schedules a single timer', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    await harness.container.read(sharedPreferencesProvider.future);
    await harness.container.read(appSettingsProvider.notifier).load();
    final notifications = harness.container.read(
      notificationServiceProvider,
    ) as FakeNotificationService;
    final controller = harness.container.read(timerControllerProvider.notifier);
    await controller.initialize();
    notifications.calls.clear();

    await Future.wait(<Future<void>>[
      controller.start(plannedSeconds: 1500),
      controller.start(plannedSeconds: 1500),
    ]);

    expect(
      notifications.calls
          .where(
            (call) =>
                call ==
                'schedule:${AppConstants.sessionCompletionNotificationId}',
          )
          .length,
      1,
    );
    expect(
      harness.container.read(timerControllerProvider).active?.plannedDuration,
      1500,
    );
  });
}
