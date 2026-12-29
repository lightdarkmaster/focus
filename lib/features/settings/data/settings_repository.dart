import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/app_database.dart';
import 'package:focus/features/settings/domain/app_settings.dart';

/// Persists settings in SQLite (`app_settings`) and lightweight flags in
/// SharedPreferences (onboarding, theme override).
class SettingsRepository {
  SettingsRepository(this._db, {this._prefs});

  final AppDatabase _db;
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<AppSettings> load() async {
    final rows = await _db.query('app_settings');
    final entries = <String, String>{
      for (final row in rows)
        row['setting_key'] as String: row['setting_value'] as String,
    };
    return AppSettings.fromSettingEntries(entries);
  }

  Future<AppSettings> save(AppSettings settings) async {
    // Only explicit keys are upserted; active_timer_state is managed separately.
    // Nullable settings that were cleared must have their old rows removed,
    // otherwise a reload resurrects the previous value.
    final entries = settings.toSettingEntries();
    await _db.transaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      for (final entry in entries.entries) {
        await txn.insert('app_settings', <String, Object?>{
          'setting_key': entry.key,
          'setting_value': entry.value,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final key in <String>[
        AppConstants.keyCustomAccentColor,
        AppConstants.keyGoalNotifiedOn,
      ]) {
        if (!entries.containsKey(key)) {
          await txn.delete(
            'app_settings',
            where: 'setting_key = ?',
            whereArgs: <Object?>[key],
          );
        }
      }
    });
    return settings;
  }

  Future<AppSettings> patch(
    AppSettings current,
    AppSettings Function(AppSettings) update,
  ) {
    final next = update(current);
    return save(next);
  }

  Future<String?> getSetting(String key) => _db.getSetting(key);

  Future<void> setSetting(String key, String value) =>
      _db.saveSetting(key, value);

  Future<void> deleteSetting(String key) => _db.delete(
    'app_settings',
    where: 'setting_key = ?',
    whereArgs: <Object?>[key],
  );

  Future<bool> isOnboardingCompleted() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.prefOnboardingCompleted) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.prefOnboardingCompleted, true);
  }

  Future<void> resetOnboarding() async {
    final prefs = await _preferences;
    await prefs.remove(AppConstants.prefOnboardingCompleted);
  }

  Future<ThemePreference?> loadThemeOverride() async {
    final prefs = await _preferences;
    final value = prefs.getString(AppConstants.prefThemeMode);
    if (value == null) return null;
    for (final mode in ThemePreference.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  Future<void> saveThemeOverride(ThemePreference mode) async {
    final prefs = await _preferences;
    await prefs.setString(AppConstants.prefThemeMode, mode.name);
  }
}
