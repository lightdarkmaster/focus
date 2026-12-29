import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/database_migrations.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/timer/data/active_timer_repository.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/active_timer_state.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initTestSqlite);

  group('schema and migrations', () {
    test('creates all five required tables and indexes', () async {
      final harness = await createHarness();
      addTearDown(harness.dispose);
      final db = await harness.db.database;

      final tables = (await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      )).map((row) => row['name'] as String).toSet();

      expect(tables, <String>{
        'timer_sessions',
        'notes',
        'timer_presets',
        'app_settings',
        'daily_statistics',
      });

      final indexes = (await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
      )).map((row) => row['name'] as String).toList();
      expect(indexes, contains('idx_sessions_start_time'));
      expect(indexes, contains('idx_notes_session_id'));
      expect(indexes, contains('idx_stats_date'));

      final foreignKeys = await db.rawQuery(
        'PRAGMA foreign_key_list(timer_sessions)',
      );
      expect(foreignKeys, isNotEmpty);
    });

    test(
      'upgrades a v1 database to v2 and backfills completed_duration',
      () async {
        final fileName =
            'migration_${DateTime.now().microsecondsSinceEpoch}.db';
        final path = p.join(
          await databaseFactoryFfi.getDatabasesPath(),
          fileName,
        );
        addTearDown(() => databaseFactoryFfi.deleteDatabase(path));

        final now = DateUtilsX.utcIso(DateTime.now().toUtc());
        Database? v1;
        v1 = await databaseFactoryFfi.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: 1,
            onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
            onCreate: (db, _) => DatabaseMigrations.run(db, 0, 1),
            onUpgrade: (db, from, to) => DatabaseMigrations.run(db, from, to),
          ),
        );
        await v1.insert('timer_sessions', <String, Object?>{
          'id': 'legacy-session',
          'session_type': 'focus',
          'start_time': now,
          'planned_duration': 1500,
          'actual_duration': 900,
          'status': 'interrupted',
          'completion_percentage': 60.0,
          'created_at': now,
          'updated_at': now,
        });
        await v1.close();

        final v2 = await databaseFactoryFfi.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: DatabaseMigrations.currentVersion,
            onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
            onCreate: (db, from) => DatabaseMigrations.run(db, 0, from),
            onUpgrade: (db, from, to) => DatabaseMigrations.run(db, from, to),
          ),
        );
        final rows = await v2.query(
          'timer_sessions',
          where: 'id = ?',
          whereArgs: <Object?>['legacy-session'],
        );
        expect(rows.single['completed_duration'], 900);
        expect(rows.single['manually_adjusted'], 0);
        await v2.close();
      },
    );
  });

  group('repositories', () {
    test(
      'notes support create, search, filter, sort, favorite and archive',
      () async {
        final harness = await createHarness();
        addTearDown(harness.dispose);
        final repo = NotesRepository(harness.db);
        final now = DateTime.now().toUtc();

        final first = await repo.create(
          Note(
            id: '',
            title: 'Deep work plan',
            content: 'Draft the architecture section',
            category: NoteCategory.work,
            isFavorite: false,
            isArchived: false,
            sessionId: null,
            createdAt: now,
            updatedAt: now,
          ),
        );
        await repo.create(
          Note(
            id: '',
            title: 'Reading list',
            content: 'Books for the winter',
            category: NoteCategory.personal,
            isFavorite: true,
            isArchived: false,
            sessionId: null,
            createdAt: now,
            updatedAt: now,
          ),
        );

        expect((await repo.getAll(const NoteQuery())).length, 2);
        expect(
          (await repo.getAll(const NoteQuery(search: 'architecture')))
              .single
              .id,
          first.id,
        );
        expect(
          (await repo.getAll(const NoteQuery(favoritesOnly: true)))
              .single
              .title,
          'Reading list',
        );
        expect(
          (await repo.getAll(const NoteQuery(category: NoteCategory.work)))
              .single
              .id,
          first.id,
        );

        await repo.toggleFavorite(first.id);
        expect((await repo.getById(first.id))!.isFavorite, isTrue);
        await repo.toggleArchive(first.id);
        expect((await repo.getAll(const NoteQuery())).length, 1);
        expect(
          (await repo.getAll(const NoteQuery(showArchived: true))).length,
          2,
        );

        await repo.delete(first.id);
        expect(await repo.getById(first.id), isNull);
      },
    );

    test(
      'sessions are idempotent and derive daily_statistics from rows',
      () async {
        final harness = await createHarness();
        addTearDown(harness.dispose);
        final repo = TimerSessionRepository(harness.db);
        final today = DateTime.now();
        final start = DateTime(today.year, today.month, today.day, 10).toUtc();
        final session = sampleSession(
          id: 'focus-1',
          start: start,
          completed: 1500,
        );

        await repo.save(session);
        await repo.save(session); // duplicate insert must be ignored
        expect((await repo.getAll()).length, 1);

        final summary = await repo.getDailySummary(today);
        expect(summary.focusSeconds, 1500);
        expect(summary.completedSessions, 1);

        final breakSession = sampleSession(
          id: 'break-1',
          start: start.add(const Duration(minutes: 25)),
          type: SessionType.shortBreak,
          completed: 300,
        );
        await repo.save(breakSession);
        expect((await repo.getDailySummary(today)).breakSeconds, 300);

        const filter = HistoryFilter(
          range: HistoryRange.today,
          kind: SessionKindFilter.focusOnly,
        );
        expect((await repo.getFiltered(filter)).length, 1);
        expect(
          (await repo.getFiltered(
            const HistoryFilter(
              range: HistoryRange.today,
              kind: SessionKindFilter.all,
            ),
          )).length,
          2,
        );

        await repo.delete('focus-1');
        expect((await repo.getDailySummary(today)).focusSeconds, 0);
        expect((await repo.getDailySummary(today)).completedSessions, 0);
      },
    );

    test('active timer state survives a database reopen', () async {
      final harness = await createHarness();
      addTearDown(harness.dispose);
      final repo = ActiveTimerRepository(harness.db);
      final now = DateTime.now().toUtc();
      final state = ActiveTimerState(
        sessionId: 'active-1',
        sessionType: SessionType.focus,
        plannedDuration: 1500,
        startTime: now,
        segmentStartedAt: now,
        accumulatedElapsedSeconds: 30,
        status: SessionStatus.running,
        presetId: AppConstants.presetClassicId,
      );
      await repo.save(state);
      await harness.db.reopen();

      final restored = await ActiveTimerRepository(harness.db).load();
      expect(restored, isNotNull);
      expect(restored!.sessionId, 'active-1');
      expect(restored.accumulatedElapsedSeconds, 30);
      expect(restored.isRunning, isTrue);

      await ActiveTimerRepository(harness.db).clear();
      expect(await ActiveTimerRepository(harness.db).load(), isNull);
    });

    test(
      'clearUserData keeps system presets and removes notes and sessions',
      () async {
        final harness = await createHarness();
        addTearDown(harness.dispose);
        final db = harness.db;
        final now = DateTime.now().toUtc();

        await db.insert('timer_presets', <String, Object?>{
          'id': AppConstants.presetClassicId,
          'name': 'Classic',
          'focus_duration': 25,
          'short_break_duration': 5,
          'long_break_duration': 15,
          'long_break_interval': 4,
          'is_default': 1,
          'is_system': 1,
          'created_at': DateUtilsX.utcIso(now),
          'updated_at': DateUtilsX.utcIso(now),
        });
        await TimerSessionRepository(db)
            .save(sampleSession(id: 's1', start: now));
        await NotesRepository(db).create(
          Note(
            id: '',
            title: 'Note',
            content: 'Body',
            category: NoteCategory.general,
            isFavorite: false,
            isArchived: false,
            sessionId: null,
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.clearUserData();
        expect((await db.query('timer_sessions')).isEmpty, isTrue);
        expect((await db.query('notes')).isEmpty, isTrue);
        expect((await db.query('daily_statistics')).isEmpty, isTrue);
        expect((await db.query('timer_presets')).length, 1);
      },
    );
  });
}
