/// Application-wide constants and default configuration values.
abstract final class AppConstants {
  static const String appName = 'Candle Focus';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Light a candle. Find your focus.';

  // Default timer configuration (seconds / counts).
  static const int defaultFocusMinutes = 25;
  static const int defaultShortBreakMinutes = 5;
  static const int defaultLongBreakMinutes = 15;
  static const int defaultLongBreakInterval = 4;
  static const int defaultDailyGoalSeconds = 2 * 60 * 60;

  static const int minDurationMinutes = 1;
  static const int maxDurationMinutes = 180;
  static const int minLongBreakInterval = 1;
  static const int maxLongBreakInterval = 12;
  static const int minDailyGoalMinutes = 5;
  static const int maxDailyGoalMinutes = 16 * 60;

  // Input limits.
  static const int maxNoteTitleLength = 120;
  static const int maxNoteContentLength = 20000;
  static const int maxPresetNameLength = 50;

  // Default system presets.
  static const String presetClassicId = 'system_classic_pomodoro';
  static const String presetDeepWorkId = 'system_deep_work';
  static const String presetStudyId = 'system_study_mode';

  // Notification IDs.
  static const int sessionCompletionNotificationId = 1001;
  static const int goalReachedNotificationId = 1002;

  // Shared preferences keys.
  static const String prefOnboardingCompleted = 'onboarding_completed';
  static const String prefThemeMode = 'theme_mode';
  static const String prefLastSelectedPresetId = 'last_selected_preset_id';

  // Settings keys stored in app_settings table.
  static const String keyActiveTimerState = 'active_timer_state';
  static const String keyThemeMode = 'theme_mode';
  static const String keyDefaultPresetId = 'default_preset_id';
  static const String keyDailyFocusGoal = 'daily_focus_goal_seconds';
  static const String keyStartOfWeek = 'start_of_week';
  static const String keyFocusDuration = 'focus_duration_minutes';
  static const String keyShortBreakDuration = 'short_break_duration_minutes';
  static const String keyLongBreakDuration = 'long_break_duration_minutes';
  static const String keyLongBreakInterval = 'long_break_interval';
  static const String keyAutoStartBreaks = 'auto_start_breaks';
  static const String keyAutoStartFocus = 'auto_start_focus';
  static const String keySoundEffects = 'sound_effects';
  static const String keyVibration = 'vibration';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyCompletionNotifications = 'completion_notifications';
  static const String keyDailyGoalNotifications = 'daily_goal_notifications';
  static const String keyCandleAnimation = 'candle_animation';
  static const String keyCandleTheme = 'candle_theme';
  static const String keyTimerVisualStyle = 'timer_visual_style';
  static const String keyHourglassTheme = 'hourglass_theme';
  static const String keyColorTheme = 'color_theme';
  static const String keyCustomAccentColor = 'custom_accent_color';
  static const String keyFontFamily = 'font_family';
  static const String keyTextScale = 'text_scale';
  static const String keyHourglassSandColor = 'hourglass_sand_color';
  static const String keyHourglassFrameStyle = 'hourglass_frame_style';
  static const String keyHourglassParticles = 'hourglass_particles_enabled';
  static const String keyKeepScreenOn = 'keep_screen_on';
  static const String keyFocusCycleCount = 'focus_cycle_count';
  static const String keyGoalNotifiedOn = 'goal_notified_on';

  static const List<String> motivationalMessages = <String>[
    'A little light, a little progress.',
    'One quiet moment at a time.',
    'Let your attention rest on what matters.',
    'Slow down, settle in, begin.',
    'Every flame starts with a spark.',
  ];
}
