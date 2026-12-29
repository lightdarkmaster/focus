import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/app_database.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';

/// CRUD for timer presets with system preset protection.
class PresetsRepository {
  PresetsRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Installs built-in presets once. Never re-creates deleted system presets
  /// if the user explicitly removed the default rows.
  Future<void> ensureSystemPresets() async {
    final existing = await _db.query(
      'timer_presets',
      columns: <String>['id'],
      where: 'is_system = ?',
      whereArgs: <Object?>[1],
    );
    if (existing.isNotEmpty) return;
    await _db.transaction((txn) async {
      for (final preset in TimerPreset.systemPresets(DateTime.now().toUtc())) {
        await txn.insert(
          'timer_presets',
          preset.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  Future<List<TimerPreset>> getAll() async {
    final rows = await _db.query(
      'timer_presets',
      orderBy: 'is_system DESC, created_at ASC',
    );
    return rows.map(TimerPreset.fromMap).toList();
  }

  Future<TimerPreset?> getById(String id) async {
    final rows = await _db.query(
      'timer_presets',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : TimerPreset.fromMap(rows.first);
  }

  Future<TimerPreset> create(TimerPreset preset) async {
    final error = preset.validate();
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now().toUtc();
    final candidate = preset.id.isEmpty
        ? preset.copyWith(
            id: _uuid.v4(),
            isSystem: false,
            createdAt: now,
            updatedAt: now,
          )
        : preset.copyWith(isSystem: false, createdAt: now, updatedAt: now);
    await _db.insert('timer_presets', candidate.toMap());
    if (candidate.isDefault) await setDefault(candidate.id);
    return candidate;
  }

  Future<TimerPreset> update(TimerPreset preset) async {
    final error = preset.validate();
    if (error != null) throw ArgumentError(error);
    final updated = preset.copyWith(updatedAt: DateTime.now().toUtc());
    final count = await _db.update(
      'timer_presets',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[updated.id],
    );
    if (count == 0) throw StateError('Preset not found: ${updated.id}');
    if (updated.isDefault) await setDefault(updated.id);
    return updated;
  }

  /// System presets are protected from permanent deletion.
  Future<void> delete(String id) async {
    final preset = await getById(id);
    if (preset == null) return;
    if (preset.isSystem) {
      throw StateError('System presets cannot be deleted');
    }
    await _db.transaction((txn) async {
      await txn.execute(
        'UPDATE timer_sessions SET preset_id = NULL WHERE preset_id = ?',
        <Object?>[id],
      );
      await txn.delete(
        'timer_presets',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
    if (preset.isDefault) {
      await setDefault(AppConstants.presetClassicId);
    }
  }

  Future<void> setDefault(String id) async {
    final preset = await getById(id);
    if (preset == null) throw StateError('Preset not found: $id');
    await _db.transaction((txn) async {
      await txn.update('timer_presets', <String, Object?>{'is_default': 0});
      await txn.update(
        'timer_presets',
        <String, Object?>{'is_default': 1},
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
  }
}
