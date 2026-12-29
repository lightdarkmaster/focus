import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'package:focus/core/database/database_migrations.dart';

/// Centralized SQLite access with version management, migrations, and
/// reusable CRUD helpers. All queries use parameter binding.
class AppDatabase {
  AppDatabase({this._factory, this.fileName = 'candle_focus.db'});

  final DatabaseFactory? _factory;
  final String fileName;

  Database? _database;
  Future<Database>? _openFuture;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    return _openFuture ??= _open();
  }

  Future<Database> _open() async {
    try {
      final factory = _factory ?? databaseFactory;
      final directory = await factory.getDatabasesPath();
      final path = p.join(directory, fileName);
      final db = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: DatabaseMigrations.currentVersion,
          onConfigure: (database) async {
            await database.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: (database, version) async {
            await DatabaseMigrations.run(database, 0, version);
          },
          onUpgrade: (database, oldVersion, newVersion) async {
            await DatabaseMigrations.run(database, oldVersion, newVersion);
          },
        ),
      );
      _database = db;
      return db;
    } finally {
      _openFuture = null;
    }
  }

  Future<T> transaction<T>(
    Future<T> Function(DatabaseExecutor txn) action,
  ) async {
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

  Future<int> insertInTransaction(
    DatabaseExecutor txn,
    String table,
    Map<String, Object?> values,
  ) => txn.insert(table, values);

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    required String where,
    required List<Object?> whereArgs,
  }) async {
    final db = await database;
    return db.update(table, values, where: where, whereArgs: whereArgs);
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
    bool? distinct,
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

<<<<<<< HEAD
=======
  Future<void> deleteSetting(String key) => delete(
    'app_settings',
    where: 'setting_key = ?',
    whereArgs: <Object?>[key],
  );

>>>>>>> 5c1d49b027620530bd1c0ccfdfb410809c0023a9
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
