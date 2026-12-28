import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/app_database.dart';
import 'package:focus/features/timer/domain/active_timer_state.dart';

/// Persists the active timer state in `app_settings` so it survives screen
/// navigation, backgrounding, process death, and device restarts.
class ActiveTimerRepository {
  ActiveTimerRepository(this._db);

  final AppDatabase _db;

  Future<ActiveTimerState?> load() async {
    final raw = await _db.getSetting(AppConstants.keyActiveTimerState);
    if (raw == null || raw.isEmpty) return null;
    try {
      final state = ActiveTimerState.fromJson(raw);
      if (state.sessionId.isEmpty || state.plannedDuration <= 0) return null;
      return state;
    } catch (_) {
      // Corrupted state must not crash startup; clear it safely.
      await clear();
      return null;
    }
  }

  Future<void> save(ActiveTimerState state) =>
      _db.saveSetting(AppConstants.keyActiveTimerState, state.toJson());

  Future<void> clear() =>
      _db.saveSetting(AppConstants.keyActiveTimerState, '');
}
