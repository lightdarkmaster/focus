import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focus/core/database/app_database.dart';
import 'package:focus/core/services/export_service.dart';
import 'package:focus/core/services/keep_screen_on_service.dart';
import 'package:focus/core/services/notification_service.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/presets/data/presets_repository.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/settings/data/settings_repository.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/data/active_timer_repository.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return SharedPreferences.getInstance();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(
    ref.watch(appDatabaseProvider),
    prefs: ref.watch(sharedPreferencesProvider).value,
  );
});

/// Recreates the repository once SharedPreferences finishes loading so the
/// onboarding flag is read from the injected instance.
final onboardingRepositoryProvider = FutureProvider<SettingsRepository>((
  ref,
) async {
  return SettingsRepository(
    ref.watch(appDatabaseProvider),
    prefs: await ref.watch(sharedPreferencesProvider.future),
  );
});

final presetsRepositoryProvider = Provider<PresetsRepository>(
  (ref) => PresetsRepository(ref.watch(appDatabaseProvider)),
);

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(appDatabaseProvider)),
);

final sessionRepositoryProvider = Provider<TimerSessionRepository>(
  (ref) => TimerSessionRepository(ref.watch(appDatabaseProvider)),
);

final activeTimerRepositoryProvider = Provider<ActiveTimerRepository>(
  (ref) => ActiveTimerRepository(ref.watch(appDatabaseProvider)),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final keepScreenOnServiceProvider = Provider<KeepScreenOnService>(
  (ref) => const KeepScreenOnService(),
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(
    ref.watch(appDatabaseProvider),
    deps: ExportServiceDeps(
      notesRepository: ref.watch(notesRepositoryProvider),
      sessionRepository: ref.watch(sessionRepositoryProvider),
    ),
  ),
);

/// Application settings state, persisted in SQLite and SharedPreferences.
class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  Future<void> load() async {
    final repo = ref.read(settingsRepositoryProvider);
    await ref.read(presetsRepositoryProvider).ensureSystemPresets();
    state = await repo.load();
  }

  Future<AppSettings> update(AppSettings next) async {
    final repo = ref.read(settingsRepositoryProvider);
    // Publish first so rapid successive patches build on the latest values.
    state = next;
    await repo.save(next);
    await repo.saveThemeOverride(next.themeMode);
    return next;
  }

  Future<AppSettings> patch(AppSettings Function(AppSettings) updater) {
    return update(updater(state));
  }

  Future<void> applyPreset(TimerPreset preset) async {
    await patch(
      (current) => current.copyWith(
        defaultPresetId: preset.id,
        focusDurationMinutes: preset.focusDuration,
        shortBreakDurationMinutes: preset.shortBreakDuration,
        longBreakDurationMinutes: preset.longBreakDuration,
        longBreakInterval: preset.longBreakInterval,
      ),
    );
    await ref.read(presetsRepositoryProvider).setDefault(preset.id);
    ref.invalidate(presetsListProvider);
  }

  Future<void> completeOnboarding({
    required int focusMinutes,
    required int dailyGoalMinutes,
  }) async {
    final current = state;
    await patch(
      (_) => current.copyWith(
        focusDurationMinutes: focusMinutes,
        dailyFocusGoalSeconds: dailyGoalMinutes * 60,
      ),
    );
    final repo = await ref.read(onboardingRepositoryProvider.future);
    await repo.completeOnboarding();
    ref.invalidate(onboardingCompletedProvider);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final repo = await ref.read(onboardingRepositoryProvider.future);
  return repo.isOnboardingCompleted();
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  switch (ref.watch(appSettingsProvider).themeMode) {
    case ThemePreference.light:
      return ThemeMode.light;
    case ThemePreference.dark:
      return ThemeMode.dark;
    case ThemePreference.system:
      return ThemeMode.system;
  }
});
