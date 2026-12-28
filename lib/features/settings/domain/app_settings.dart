import 'package:focus/core/constants/app_constants.dart';

enum ThemePreference { system, light, dark }

enum StartOfWeek { monday, saturday, sunday }

enum CandleAnimation { gentle, lively, off }

enum CandleThemeStyle {
  classicIvory,
  goldenAmber,
  midnightBlack,
  lavender,
  rose,
  forestGreen,
}

extension StartOfWeekX on StartOfWeek {
  int get weekday {
    switch (this) {
      case StartOfWeek.monday:
        return 1;
      case StartOfWeek.saturday:
        return 6;
      case StartOfWeek.sunday:
        return 7;
    }
  }

  String get label {
    switch (this) {
      case StartOfWeek.monday:
        return 'Monday';
      case StartOfWeek.saturday:
        return 'Saturday';
      case StartOfWeek.sunday:
        return 'Sunday';
    }
  }
}

extension CandleAnimationX on CandleAnimation {
  String get label {
    switch (this) {
      case CandleAnimation.gentle:
        return 'Gentle';
      case CandleAnimation.lively:
        return 'Lively';
      case CandleAnimation.off:
        return 'Still';
    }
  }
}

extension CandleThemeStyleX on CandleThemeStyle {
  String get label {
    switch (this) {
      case CandleThemeStyle.classicIvory:
        return 'Classic Ivory';
      case CandleThemeStyle.goldenAmber:
        return 'Golden Amber';
      case CandleThemeStyle.midnightBlack:
        return 'Midnight Black';
      case CandleThemeStyle.lavender:
        return 'Lavender';
      case CandleThemeStyle.rose:
        return 'Rose';
      case CandleThemeStyle.forestGreen:
        return 'Forest Green';
    }
  }

  String get description {
    switch (this) {
      case CandleThemeStyle.classicIvory:
        return 'Soft ivory wax, warm amber glow';
      case CandleThemeStyle.goldenAmber:
        return 'Honeyed wax and rich golden light';
      case CandleThemeStyle.midnightBlack:
        return 'Deep charcoal wax with a silver-gold flame';
      case CandleThemeStyle.lavender:
        return 'Calm lilac wax with a gentle violet halo';
      case CandleThemeStyle.rose:
        return 'Blush wax with a soft rosy atmosphere';
      case CandleThemeStyle.forestGreen:
        return 'Mossy wax with a warm woodland glow';
    }
  }
}


/// Application-wide preferences stored in `app_settings`.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemePreference.system,
    this.defaultPresetId = AppConstants.presetClassicId,
    this.dailyFocusGoalSeconds = AppConstants.defaultDailyGoalSeconds,
    this.startOfWeek = StartOfWeek.monday,
    this.focusDurationMinutes = AppConstants.defaultFocusMinutes,
    this.shortBreakDurationMinutes = AppConstants.defaultShortBreakMinutes,
    this.longBreakDurationMinutes = AppConstants.defaultLongBreakMinutes,
    this.longBreakInterval = AppConstants.defaultLongBreakInterval,
    this.autoStartBreaks = false,
    this.autoStartFocus = false,
    this.soundEffects = true,
    this.vibration = true,
    this.notificationsEnabled = true,
    this.completionNotifications = true,
    this.dailyGoalNotifications = true,
    this.candleAnimation = CandleAnimation.gentle,
    this.candleTheme = CandleThemeStyle.classicIvory,
    this.focusCycleCount = 0,
    this.goalNotifiedOn,
  });

  final ThemePreference themeMode;
  final String defaultPresetId;
  final int dailyFocusGoalSeconds;
  final StartOfWeek startOfWeek;
  final int focusDurationMinutes;
  final int shortBreakDurationMinutes;
  final int longBreakDurationMinutes;
  final int longBreakInterval;
  final bool autoStartBreaks;
  final bool autoStartFocus;
  final bool soundEffects;
  final bool vibration;
  final bool notificationsEnabled;
  final bool completionNotifications;
  final bool dailyGoalNotifications;
  final CandleAnimation candleAnimation;
  final CandleThemeStyle candleTheme;
  final int focusCycleCount;
  final String? goalNotifiedOn;

  AppSettings copyWith({
    ThemePreference? themeMode,
    String? defaultPresetId,
    int? dailyFocusGoalSeconds,
    StartOfWeek? startOfWeek,
    int? focusDurationMinutes,
    int? shortBreakDurationMinutes,
    int? longBreakDurationMinutes,
    int? longBreakInterval,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? soundEffects,
    bool? vibration,
    bool? notificationsEnabled,
    bool? completionNotifications,
    bool? dailyGoalNotifications,
    CandleAnimation? candleAnimation,
    CandleThemeStyle? candleTheme,
    int? focusCycleCount,
    String? goalNotifiedOn,
    bool clearGoalNotifiedOn = false,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultPresetId: defaultPresetId ?? this.defaultPresetId,
      dailyFocusGoalSeconds:
          (dailyFocusGoalSeconds ?? this.dailyFocusGoalSeconds).clamp(
            AppConstants.minDailyGoalMinutes * 60,
            AppConstants.maxDailyGoalMinutes * 60,
          ),
      startOfWeek: startOfWeek ?? this.startOfWeek,
      focusDurationMinutes:
          (focusDurationMinutes ?? this.focusDurationMinutes).clamp(
            AppConstants.minDurationMinutes,
            AppConstants.maxDurationMinutes,
          ),
      shortBreakDurationMinutes:
          (shortBreakDurationMinutes ?? this.shortBreakDurationMinutes).clamp(
            AppConstants.minDurationMinutes,
            AppConstants.maxDurationMinutes,
          ),
      longBreakDurationMinutes:
          (longBreakDurationMinutes ?? this.longBreakDurationMinutes).clamp(
            AppConstants.minDurationMinutes,
            AppConstants.maxDurationMinutes,
          ),
      longBreakInterval: (longBreakInterval ?? this.longBreakInterval).clamp(
        AppConstants.minLongBreakInterval,
        AppConstants.maxLongBreakInterval,
      ),
      autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      soundEffects: soundEffects ?? this.soundEffects,
      vibration: vibration ?? this.vibration,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      completionNotifications:
          completionNotifications ?? this.completionNotifications,
      dailyGoalNotifications:
          dailyGoalNotifications ?? this.dailyGoalNotifications,
      candleAnimation: candleAnimation ?? this.candleAnimation,
      candleTheme: candleTheme ?? this.candleTheme,
      focusCycleCount: (focusCycleCount ?? this.focusCycleCount).clamp(0, 1 << 30),
      goalNotifiedOn: clearGoalNotifiedOn ? null : (goalNotifiedOn ?? this.goalNotifiedOn),
    );
  }

  Map<String, String> toSettingEntries() {
    final entries = <String, String>{
        AppConstants.keyThemeMode: themeMode.name,
        AppConstants.keyDefaultPresetId: defaultPresetId,
        AppConstants.keyDailyFocusGoal: dailyFocusGoalSeconds.toString(),
        AppConstants.keyStartOfWeek: startOfWeek.name,
        AppConstants.keyFocusDuration: focusDurationMinutes.toString(),
        AppConstants.keyShortBreakDuration:
            shortBreakDurationMinutes.toString(),
        AppConstants.keyLongBreakDuration:
            longBreakDurationMinutes.toString(),
        AppConstants.keyLongBreakInterval: longBreakInterval.toString(),
        AppConstants.keyAutoStartBreaks: autoStartBreaks.toString(),
        AppConstants.keyAutoStartFocus: autoStartFocus.toString(),
        AppConstants.keySoundEffects: soundEffects.toString(),
        AppConstants.keyVibration: vibration.toString(),
        AppConstants.keyNotificationsEnabled: notificationsEnabled.toString(),
        AppConstants.keyCompletionNotifications:
            completionNotifications.toString(),
        AppConstants.keyDailyGoalNotifications:
            dailyGoalNotifications.toString(),
        AppConstants.keyCandleAnimation: candleAnimation.name,
        AppConstants.keyCandleTheme: candleTheme.name,
        AppConstants.keyFocusCycleCount: focusCycleCount.toString(),
    };
    if (goalNotifiedOn != null) {
      entries[AppConstants.keyGoalNotifiedOn] = goalNotifiedOn!;
    }
    return entries;
  }

  factory AppSettings.fromSettingEntries(Map<String, String> values) {
    int intValue(String key, int fallback) =>
        int.tryParse(values[key] ?? '') ?? fallback;
    int boundedInt(String key, int fallback, int min, int max) =>
        intValue(key, fallback).clamp(min, max);
    bool boolValue(String key, bool fallback) =>
        (values[key] ?? '').toLowerCase() == 'true'
            ? true
            : (values[key] ?? '').toLowerCase() == 'false'
                ? false
                : fallback;

    return AppSettings(
      themeMode: ThemePreference.values.firstWhere(
        (e) => e.name == values[AppConstants.keyThemeMode],
        orElse: () => ThemePreference.system,
      ),
      defaultPresetId: values[AppConstants.keyDefaultPresetId] ??
          AppConstants.presetClassicId,
      dailyFocusGoalSeconds: boundedInt(
        AppConstants.keyDailyFocusGoal,
        AppConstants.defaultDailyGoalSeconds,
        AppConstants.minDailyGoalMinutes * 60,
        AppConstants.maxDailyGoalMinutes * 60,
      ),
      startOfWeek: StartOfWeek.values.firstWhere(
        (e) => e.name == values[AppConstants.keyStartOfWeek],
        orElse: () => StartOfWeek.monday,
      ),
      focusDurationMinutes: boundedInt(
        AppConstants.keyFocusDuration,
        AppConstants.defaultFocusMinutes,
        AppConstants.minDurationMinutes,
        AppConstants.maxDurationMinutes,
      ),
      shortBreakDurationMinutes: boundedInt(
        AppConstants.keyShortBreakDuration,
        AppConstants.defaultShortBreakMinutes,
        AppConstants.minDurationMinutes,
        AppConstants.maxDurationMinutes,
      ),
      longBreakDurationMinutes: boundedInt(
        AppConstants.keyLongBreakDuration,
        AppConstants.defaultLongBreakMinutes,
        AppConstants.minDurationMinutes,
        AppConstants.maxDurationMinutes,
      ),
      longBreakInterval: boundedInt(
        AppConstants.keyLongBreakInterval,
        AppConstants.defaultLongBreakInterval,
        AppConstants.minLongBreakInterval,
        AppConstants.maxLongBreakInterval,
      ),
      autoStartBreaks: boolValue(AppConstants.keyAutoStartBreaks, false),
      autoStartFocus: boolValue(AppConstants.keyAutoStartFocus, false),
      soundEffects: boolValue(AppConstants.keySoundEffects, true),
      vibration: boolValue(AppConstants.keyVibration, true),
      notificationsEnabled:
          boolValue(AppConstants.keyNotificationsEnabled, true),
      completionNotifications:
          boolValue(AppConstants.keyCompletionNotifications, true),
      dailyGoalNotifications:
          boolValue(AppConstants.keyDailyGoalNotifications, true),
      candleAnimation: CandleAnimation.values.firstWhere(
        (e) => e.name == values[AppConstants.keyCandleAnimation],
        orElse: () => CandleAnimation.gentle,
      ),
      candleTheme: CandleThemeStyle.values.firstWhere(
        (e) => e.name == values[AppConstants.keyCandleTheme],
        orElse: () => CandleThemeStyle.classicIvory,
      ),
      focusCycleCount: boundedInt(AppConstants.keyFocusCycleCount, 0, 0, 1 << 30),
      goalNotifiedOn: values[AppConstants.keyGoalNotifiedOn],
    );
  }
}
