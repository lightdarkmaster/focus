import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/app_database.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

class ImportResult {
  const ImportResult({
    required this.notes,
    required this.sessions,
    required this.presets,
  });

  final int notes;
  final int sessions;
  final int presets;
}

/// Offline JSON backup/restore and CSV export for notes and session history.
class ExportService {
  ExportService(this._db, {ExportServiceDeps? deps})
    : _notesRepo = deps?.notesRepository ?? NotesRepository(_db),
      _sessionsRepo = deps?.sessionRepository ?? TimerSessionRepository(_db);

  final AppDatabase _db;
  final NotesRepository _notesRepo;
  final TimerSessionRepository _sessionsRepo;

  static const String _format = 'candle_focus_backup';
  static const int _version = 1;

  Future<String> exportJson() async {
    final notes = await _db.query('notes', orderBy: 'created_at ASC');
    final sessions = await _db.query(
      'timer_sessions',
      orderBy: 'start_time ASC',
    );
    final presets = await _db.query('timer_presets');
    final settings = await _db.query('app_settings');

    final data = <String, Object?>{
      'format': _format,
      'version': _version,
      'exportedAt': DateUtilsX.utcIso(DateTime.now().toUtc()),
      'notes': notes,
      'sessions': sessions,
      'presets': presets.where((row) => row['is_system'] != 1).toList(),
      'settings': <String, String>{
        for (final row in settings)
          if (row['setting_key'] != AppConstants.keyActiveTimerState)
            row['setting_key'] as String: row['setting_value'] as String,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<String> exportNotesCsv() async {
    final notes = await _notesRepo.getAll(const NoteQuery(showArchived: true));
    final buffer = StringBuffer()
      ..writeln(
        'id,title,content,category,is_favorite,is_archived,session_id,created_at,updated_at',
      );
    for (final note in notes) {
      buffer.writeln(
        <Object?>[
          note.id,
          note.title,
          note.content,
          note.category.label,
          note.isFavorite ? 1 : 0,
          note.isArchived ? 1 : 0,
          note.sessionId ?? '',
          DateUtilsX.utcIso(note.createdAt),
          DateUtilsX.utcIso(note.updatedAt),
        ].map(_csvCell).join(','),
      );
    }
    return buffer.toString();
  }

  Future<String> exportSessionsCsv() async {
    final sessions = await _sessionsRepo.getAll();
    final buffer = StringBuffer()
      ..writeln(
        'id,session_type,start_time,end_time,planned_duration,actual_duration,completed_duration,status,completion_percentage,preset_id,manually_adjusted',
      );
    for (final session in sessions) {
      buffer.writeln(
        <Object?>[
          session.id,
          session.sessionType.name,
          DateUtilsX.utcIso(session.start),
          session.end == null ? '' : DateUtilsX.utcIso(session.end!),
          session.plannedDuration,
          session.actualDuration,
          session.completedDuration,
          session.status.name,
          session.completionPercentage.toStringAsFixed(2),
          session.presetId ?? '',
          session.manuallyAdjusted ? 1 : 0,
        ].map(_csvCell).join(','),
      );
    }
    return buffer.toString();
  }

  /// Validates and imports a backup file. Duplicate IDs are ignored by default
  /// unless [replaceExisting] is true. Runs atomically in one transaction.
  Future<ImportResult> importJson(
    String source, {
    bool replaceExisting = false,
  }) async {
    final dynamic raw;
    try {
      raw = jsonDecode(source);
    } catch (_) {
      throw const FormatException('The file is not valid JSON.');
    }
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    if (raw['format'] != _format) {
      throw const FormatException('This is not a Candle Focus backup file.');
    }
    final rawVersion = raw['version'];
    final int version;
    if (rawVersion == null) {
      version = 0;
    } else if (rawVersion is num) {
      version = rawVersion.toInt();
    } else {
      throw const FormatException('Backup version must be a number.');
    }
    if (version < 0) {
      throw const FormatException('Backup version is invalid.');
    }
    if (version > _version) {
      throw FormatException(
        'Backup version $version is newer than supported ($_version).',
      );
    }

    List<dynamic> recordList(String key) {
      final value = raw[key];
      if (value == null) return <dynamic>[];
      if (value is! List) {
        throw FormatException('Backup field "$key" must be a list.');
      }
      return value;
    }

    final rawNotes = recordList('notes');
    final rawSessions = recordList('sessions');
    final rawPresets = recordList('presets');

    // Validate everything before touching the database.
    final notes = <Note>[];
    for (final entry in rawNotes) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid note record in backup.');
      }
      try {
        notes.add(NotesRepository.parseImported(entry));
      } on TypeError {
        throw const FormatException('Invalid note record in backup.');
      }
    }

    final sessions = <TimerSession>[];
    for (final entry in rawSessions) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid session record in backup.');
      }
      final TimerSession session;
      try {
        session = _parseImportedSession(entry);
      } on TypeError {
        throw const FormatException('Invalid session record in backup.');
      }
      if (session.id.isEmpty || session.plannedDuration < 0) {
        throw const FormatException(
          'Session record is missing required fields.',
        );
      }
      sessions.add(session);
    }

    final presets = <TimerPreset>[];
    for (final entry in rawPresets) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid preset record in backup.');
      }
      final TimerPreset preset;
      try {
        preset = TimerPreset.fromMap(entry);
      } on TypeError {
        throw const FormatException('Invalid preset record in backup.');
      }
      if (preset.isSystem) continue; // System presets are managed locally.
      final error = preset.validate();
      if (error != null) throw FormatException('Invalid preset: $error');
      presets.add(preset);
    }

    var importedNotes = 0;
    var importedSessions = 0;
    var importedPresets = 0;

    await _db.transaction((txn) async {
      // Use update-then-insert instead of SQLite REPLACE: REPLACE deletes the
      // conflicting row first, which fires ON DELETE SET NULL and detaches
      // notes/other sessions that still reference the replaced record.
      Future<bool> upsert(String table, Map<String, Object?> values) async {
        if (replaceExisting) {
          final updated = await txn.update(
            table,
            values,
            where: 'id = ?',
            whereArgs: <Object?>[values['id']],
          );
          if (updated > 0) return true;
          await txn.insert(table, values);
          return true;
        }
        final rowId = await txn.insert(
          table,
          values,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        return rowId > 0;
      }

      // Sessions must be inserted before notes because notes reference sessions.
      for (final preset in presets) {
        if (await upsert('timer_presets', preset.toMap())) {
          importedPresets++;
        }
      }
      // Drop references to rows that neither the backup nor this device has,
      // otherwise one dangling foreign key aborts the whole import.
      Future<Set<Object?>> ids(String table) async => <Object?>{
        for (final row in await txn.query(table, columns: <String>['id']))
          row['id'],
      };
      final presetIds = await ids('timer_presets');
      for (final session in sessions) {
        final values = session.toMap();
        if (!presetIds.contains(values['preset_id'])) {
          values['preset_id'] = null;
        }
        if (await upsert('timer_sessions', values)) {
          importedSessions++;
        }
      }
      final sessionIds = await ids('timer_sessions');
      for (final note in notes) {
        final values = note.toMap();
        if (!sessionIds.contains(values['session_id'])) {
          values['session_id'] = null;
        }
        if (await upsert('notes', values)) {
          importedNotes++;
        }
      }
      if (replaceExisting && raw['settings'] is Map) {
        final entries = Map<String, dynamic>.from(raw['settings'] as Map);
        for (final entry in entries.entries) {
          if (entry.value is! String ||
              entry.key == AppConstants.keyActiveTimerState) {
            continue;
          }
          final value = <String, Object?>{
            'setting_key': entry.key,
            'setting_value': entry.value,
            'updated_at': DateUtilsX.utcIso(DateTime.now().toUtc()),
          };
          final updated = await txn.update(
            'app_settings',
            value,
            where: 'setting_key = ?',
            whereArgs: <Object?>[entry.key],
          );
          if (updated == 0) {
            await txn.insert('app_settings', value);
          }
        }
      }
    });

    await _sessionsRepo.recalculateAllStatistics();
    return ImportResult(
      notes: importedNotes,
      sessions: importedSessions,
      presets: importedPresets,
    );
  }

  TimerSession _parseImportedSession(Map<String, dynamic> map) {
    final now = DateUtilsX.utcIso(DateTime.now().toUtc());
    return TimerSession.fromMap(<String, Object?>{
      ...map,
      'created_at': map['created_at'] ?? now,
      'updated_at': map['updated_at'] ?? now,
    });
  }

  String _csvCell(Object? value) {
    final text = value?.toString() ?? '';
    if (text.contains(',') ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }
}

class ExportServiceDeps {
  const ExportServiceDeps({
    required this.notesRepository,
    required this.sessionRepository,
  });

  final NotesRepository notesRepository;
  final TimerSessionRepository sessionRepository;
}
