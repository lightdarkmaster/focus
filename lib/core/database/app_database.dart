import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:focus/core/database/database_migrations.dart';

/// Central SQLite database for Candle Focus.
///
/// This class owns the database lifecycle and exposes small helper methods for
/// CRUD access. Feature repositories keep SQL localized and testable.
class AppDatabase {
  AppDatabase({String? fileName, String? databaseName})
    : databaseName =
          fileName ?? databaseName ?? DatabaseMigrations.databaseName;

  final String databaseName;

  /// Backward-compatible alias used by tests/helpers.
  String get fileName => databaseName;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, databaseName);
    return openDatabase(
      path,
      version: DatabaseMigrations.currentVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) async {
        await DatabaseMigrations.run(db, 0, version);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await DatabaseMigrations.run(db, oldVersion, newVersion);
      },
    );
  }

  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return db.transaction(action);
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm conflictAlgorithm = ConflictAlgorithm.abort,
  }) async {
    final db = await database;
    return db.insert(table, values, conflictAlgorithm: conflictAlgorithm);
  }

  Future<List<int>> insertBatch(
    String table,
    List<Map<String, Object?>> rows, {
    ConflictAlgorithm conflictAlgorithm = ConflictAlgorithm.abort,
  }) async {
    if (rows.isEmpty) return const <int>[];
    final db = await database;
    final batch = db.batch();
    for (final row in rows) {
      batch.insert(table, row, conflictAlgorithm: conflictAlgorithm);
    }
    final results = await batch.commit(noResult: false, continueOnError: false);
    return results.cast<int>();
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm conflictAlgorithm = ConflictAlgorithm.abort,
  }) async {
    final db = await database;
    return db.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs,
      conflictAlgorithm: conflictAlgorithm,
    );
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    bool distinct = false,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return db.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    final db = await database;
    return db.rawQuery(sql, arguments);
  }

  Future<String?> getSetting(String key) async {
    final rows = await query(
      'app_settings',
      columns: <String>['setting_value'],
      where: 'setting_key = ?',
      whereArgs: <Object?>[key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['setting_value'] as String?;
  }

  Future<void> saveSetting(String key, String value) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await insert('app_settings', <String, Object?>{
      'setting_key': key,
      'setting_value': value,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSetting(String key) => delete(
    'app_settings',
    where: 'setting_key = ?',
    whereArgs: <Object?>[key],
  );

  Future<void> saveSettings(Map<String, String> entries) async {
    await transaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      for (final entry in entries.entries) {
        await txn.insert('app_settings', <String, Object?>{
          'setting_key': entry.key,
          'setting_value': entry.value,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  /// Deletes user data while preserving system presets and settings.
  Future<void> clearUserData({bool includeSettings = false}) async {
    await transaction((txn) async {
      await txn.delete('notes');
      await txn.delete('timer_sessions');
      await txn.delete('daily_statistics');
      await txn.delete(
        'timer_presets',
        where: 'is_system = ?',
        whereArgs: <Object?>[0],
      );
      if (includeSettings) {
        await txn.delete('app_settings');
      }
    });
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }

  /// Recreates the database handle (useful for restore / migration tests).
  Future<void> reopen() async => close();
}
