import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:focus/core/services/export_service.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(initTestSqlite);

  test('JSON export and import round-trips notes and sessions', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final notes = NotesRepository(harness.db);
    final sessions = TimerSessionRepository(harness.db);
    final service = ExportService(harness.db);

    final now = DateTime.now().toUtc();
    final session = sampleSession(
      id: 'session-export',
      start: now,
      completed: 1200,
    );
    await sessions.save(session);
    await notes.create(
      Note(
        id: 'note-export',
        title: 'Focus notes, with comma',
        content: 'Line one\n"quoted" line two',
        category: NoteCategory.ideas,
        isFavorite: true,
        isArchived: false,
        sessionId: session.id,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final backup = await service.exportJson();
    final decoded = jsonDecode(backup) as Map<String, dynamic>;
    expect(decoded['format'], 'candle_focus_backup');
    expect(decoded['sessions'], hasLength(1));
    expect(decoded['notes'], hasLength(1));

    await harness.db.clearUserData(includeSettings: true);
    expect((await sessions.getAll()).isEmpty, isTrue);
    expect((await notes.getAll(const NoteQuery())).isEmpty, isTrue);

    final result = await service.importJson(backup);
    expect(result.sessions, 1);
    expect(result.notes, 1);
    expect((await sessions.getAll()).single.id, session.id);
    expect(
      (await notes.getForSession(session.id)).single.title,
      'Focus notes, with comma',
    );
    expect((await sessions.getDailySummary(DateTime.now())).focusSeconds, 1200);
  });

  test('CSV exports escape commas, quotes and newlines', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final service = ExportService(harness.db);
    final now = DateTime.now().toUtc();

    await NotesRepository(harness.db).create(
      Note(
        id: '',
        title: 'Hello, "world"',
        content: 'First line\nSecond line',
        category: NoteCategory.work,
        isFavorite: false,
        isArchived: false,
        sessionId: null,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final csv = await service.exportNotesCsv();
    expect(csv, contains('"Hello, ""world"""'));
    expect(csv, contains('"First line\nSecond line"'));
  });

  test('invalid backup is rejected before modifying the database', () async {
    final harness = await createHarness();
    addTearDown(harness.dispose);
    final sessions = TimerSessionRepository(harness.db);
    final service = ExportService(harness.db);
    await sessions.save(
      sampleSession(id: 'existing', start: DateTime.now().toUtc()),
    );

    await expectLater(service.importJson('{not json'), throwsFormatException);
    await expectLater(
      service.importJson(jsonEncode(<String, Object?>{'format': 'other'})),
      throwsFormatException,
    );
    final badBackup = jsonEncode(<String, Object?>{
      'format': 'candle_focus_backup',
      'version': 1,
      'notes': <Object?>[
        <String, Object?>{'id': 'bad', 'title': '', 'content': ''},
      ],
      'sessions': <Object?>[],
    });
    await expectLater(service.importJson(badBackup), throwsArgumentError);
    expect((await sessions.getAll()).length, 1);
  });
}
