import 'package:sqflite/sqflite.dart';

/// Versioned SQLite migrations. Each index corresponds to `fromVersion`,
/// so migration at index 0 upgrades an empty database to version 1.
abstract final class DatabaseMigrations {
  static const String databaseName = 'candle_focus.db';
  static const int latestVersion = currentVersion;
  static const int currentVersion = 3;

  static final List<Future<void> Function(DatabaseExecutor db)> migrations =
      <Future<void> Function(DatabaseExecutor db)>[
        _createInitialSchema,
        _addSessionMetadata,
        _refreshHourglassThemeDefaults,
      ];

  static Future<void> onCreate(DatabaseExecutor db, int version) =>
      run(db, 0, version);

  static Future<void> onUpgrade(DatabaseExecutor db, int from, int to) =>
      run(db, from, to);

  static Future<void> run(DatabaseExecutor db, int from, int to) async {
    for (var version = from; version < to; version++) {
      if (version >= migrations.length) {
        throw StateError('Missing SQLite migration for version $version');
      }
      await migrations[version](db);
    }
  }

  static Future<void> _createInitialSchema(DatabaseExecutor db) async {
    const statements = <String>[
      '''
      CREATE TABLE IF NOT EXISTS timer_presets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        focus_duration INTEGER NOT NULL,
        short_break_duration INTEGER NOT NULL,
        long_break_duration INTEGER NOT NULL,
        long_break_interval INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_system INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS timer_sessions (
        id TEXT PRIMARY KEY,
        session_type TEXT NOT NULL,
        preset_id TEXT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NULL,
        planned_duration INTEGER NOT NULL,
        actual_duration INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL,
        completion_percentage REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (preset_id) REFERENCES timer_presets(id) ON DELETE SET NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS notes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'General',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        session_id TEXT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES timer_sessions(id) ON DELETE SET NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER PRIMARY KEY,
        setting_key TEXT UNIQUE NOT NULL,
        setting_value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS daily_statistics (
        id TEXT PRIMARY KEY,
        date TEXT UNIQUE NOT NULL,
        total_focus_seconds INTEGER NOT NULL DEFAULT 0,
        total_break_seconds INTEGER NOT NULL DEFAULT 0,
        completed_sessions INTEGER NOT NULL DEFAULT 0,
        interrupted_sessions INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
      ''',
      'CREATE INDEX IF NOT EXISTS idx_sessions_start_time ON timer_sessions(start_time DESC)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_status ON timer_sessions(status)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_type ON timer_sessions(session_type)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_preset_id ON timer_sessions(preset_id)',
      'CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_notes_created_at ON notes(created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_notes_category ON notes(category)',
      'CREATE INDEX IF NOT EXISTS idx_notes_session_id ON notes(session_id)',
      'CREATE INDEX IF NOT EXISTS idx_stats_date ON daily_statistics(date DESC)',
    ];

    for (final sql in statements) {
      await db.execute(sql);
    }
  }

  /// Version 2 adds explicit completed duration and a manual-adjustment flag
  /// so edited historical records remain clearly distinguishable.
  static Future<void> _addSessionMetadata(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(timer_sessions)');
    final names = columns.map((row) => row['name'] as String).toSet();

    if (!names.contains('completed_duration')) {
      await db.execute(
        'ALTER TABLE timer_sessions ADD COLUMN completed_duration INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'UPDATE timer_sessions SET completed_duration = '
        'CASE WHEN status = \'completed\' THEN planned_duration '
        'ELSE MIN(actual_duration, planned_duration) END',
      );
    }
    if (!names.contains('manually_adjusted')) {
      await db.execute(
        'ALTER TABLE timer_sessions ADD COLUMN manually_adjusted INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  /// Version 3 retires the legacy forced default overrides that made every
  /// hourglass theme render with the same wood frame and golden sand, and maps
  /// old theme ids onto the redesigned six-theme set.
  static Future<void> _refreshHourglassThemeDefaults(
    DatabaseExecutor db,
  ) async {
    await db.update(
      'app_settings',
      <String, Object?>{'setting_value': 'matchTheme'},
      where: 'setting_key = ? AND setting_value = ?',
      whereArgs: <Object?>['hourglass_sand_color', 'golden'],
    );
    await db.update(
      'app_settings',
      <String, Object?>{'setting_value': 'matchTheme'},
      where: 'setting_key = ? AND setting_value = ?',
      whereArgs: <Object?>['hourglass_frame_style', 'wood'],
    );
    const legacyThemeMap = <String, String>{
      'classicHourglass': 'classicAmber',
      'goldenHourglass': 'classicAmber',
      'vintageHourglass': 'classicAmber',
      'minimalistHourglass': 'ocean',
      'oceanBlueHourglass': 'ocean',
      'woodenRusticHourglass': 'forest',
      'roseGoldHourglass': 'rose',
      'obsidianHourglass': 'obsidian',
    };
    for (final entry in legacyThemeMap.entries) {
      await db.update(
        'app_settings',
        <String, Object?>{'setting_value': entry.value},
        where: 'setting_key = ? AND setting_value = ?',
        whereArgs: <Object?>['hourglass_theme', entry.key],
      );
    }
  }
}
