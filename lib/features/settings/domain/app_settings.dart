import 'package:focus/core/constants/app_constants.dart';

enum ThemePreference { system, light, dark }

enum StartOfWeek { monday, saturday, sunday }

enum CandleAnimation { gentle, lively, off }

enum AppColorTheme {
  candleAmber,
  oceanBlue,
  forestGreen,
  rose,
  lavender,
  pureBlack,
}

extension AppColorThemeX on AppColorTheme {
  String get label {
    switch (this) {
      case AppColorTheme.candleAmber:
        return 'Candle Amber';
      case AppColorTheme.oceanBlue:
        return 'Ocean Blue';
      case AppColorTheme.forestGreen:
        return 'Forest Green';
      case AppColorTheme.rose:
        return 'Rose';
      case AppColorTheme.lavender:
        return 'Lavender';
      case AppColorTheme.pureBlack:
        return 'Pure Black';
    }
  }
}

enum AppFontFamily { system, inter, poppins, lora, robotoMono }

extension AppFontFamilyX on AppFontFamily {
  String get label {
    switch (this) {
      case AppFontFamily.system:
        return 'Default';
      case AppFontFamily.inter:
        return 'Inter';
      case AppFontFamily.poppins:
        return 'Poppins';
      case AppFontFamily.lora:
        return 'Lora';
      case AppFontFamily.robotoMono:
        return 'Roboto Mono';
    }
  }

  String? get fontFamily {
    switch (this) {
      case AppFontFamily.system:
        return null;
      case AppFontFamily.inter:
        return 'Inter';
      case AppFontFamily.poppins:
        return 'Poppins';
      case AppFontFamily.lora:
        return 'Lora';
      case AppFontFamily.robotoMono:
        return 'RobotoMono';
    }
  }
}

enum AppTextScale { small, medium, large }

extension AppTextScaleX on AppTextScale {
  String get label {
    switch (this) {
      case AppTextScale.small:
        return 'Small';
      case AppTextScale.medium:
        return 'Medium';
      case AppTextScale.large:
        return 'Large';
    }
  }

  double get factor {
    switch (this) {
      case AppTextScale.small:
        return 0.92;
      case AppTextScale.medium:
        return 1.0;
      case AppTextScale.large:
        return 1.12;
    }
  }
}

enum HourglassSandColor { golden, white, redDesert, blackVolcanic, matchTheme }

extension HourglassSandColorX on HourglassSandColor {
  String get label {
    switch (this) {
      case HourglassSandColor.golden:
        return 'Golden';
      case HourglassSandColor.white:
        return 'White';
      case HourglassSandColor.redDesert:
        return 'Red Desert';
      case HourglassSandColor.blackVolcanic:
        return 'Black Volcanic';
      case HourglassSandColor.matchTheme:
        return 'Match Theme';
    }
  }
}

enum HourglassFrameStyle { matchTheme, wood, metal, minimal }

extension HourglassFrameStyleX on HourglassFrameStyle {
  String get label {
    switch (this) {
      case HourglassFrameStyle.matchTheme:
        return 'Match Theme';
      case HourglassFrameStyle.wood:
        return 'Wood';
      case HourglassFrameStyle.metal:
        return 'Metal';
      case HourglassFrameStyle.minimal:
        return 'Minimal';
    }
  }
}

enum CandleThemeStyle { classic, ocean, forest, rose, obsidian, royal }

enum HourglassThemeStyle { classicAmber, ocean, forest, rose, obsidian, royal }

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
      case CandleThemeStyle.classic:
        return 'Classic';
      case CandleThemeStyle.ocean:
        return 'Ocean';
      case CandleThemeStyle.forest:
        return 'Forest';
      case CandleThemeStyle.rose:
        return 'Rose';
      case CandleThemeStyle.obsidian:
        return 'Obsidian';
      case CandleThemeStyle.royal:
        return 'Royal';
    }
  }

  String get description {
    switch (this) {
      case CandleThemeStyle.classic:
        return 'Tall ivory taper in a brass holder with a warm teardrop flame.';
      case CandleThemeStyle.ocean:
        return 'Wide pale blue pillar with wavy rim on a slate dish with shells.';
      case CandleThemeStyle.forest:
        return 'Green soy candle in an amber jar with its wooden lid beside it.';
      case CandleThemeStyle.rose:
        return 'Layered rose-shaped pink candle on a porcelain saucer.';
      case CandleThemeStyle.obsidian:
        return 'Black hexagonal column with gold rim on a marble block.';
      case CandleThemeStyle.royal:
        return 'Three purple candles of different heights on a silver candelabrum.';
    }
  }
}

CandleThemeStyle _parseCandleTheme(String? raw) {
  switch (raw) {
    case 'classic':
    case 'classicIvory':
    case 'goldenAmber':
      return CandleThemeStyle.classic;
    case 'ocean':
      return CandleThemeStyle.ocean;
    case 'forest':
    case 'forestGreen':
      return CandleThemeStyle.forest;
    case 'rose':
      return CandleThemeStyle.rose;
    case 'obsidian':
    case 'midnightBlack':
      return CandleThemeStyle.obsidian;
    case 'royal':
    case 'lavender':
      return CandleThemeStyle.royal;
    default:
      return CandleThemeStyle.classic;
  }
}

extension HourglassThemeStyleX on HourglassThemeStyle {
  String get label {
    switch (this) {
      case HourglassThemeStyle.classicAmber:
        return 'Classic Amber';
      case HourglassThemeStyle.ocean:
        return 'Ocean';
      case HourglassThemeStyle.forest:
        return 'Forest';
      case HourglassThemeStyle.rose:
        return 'Rose';
      case HourglassThemeStyle.obsidian:
        return 'Obsidian';
      case HourglassThemeStyle.royal:
        return 'Royal';
    }
  }

  String get description {
    switch (this) {
      case HourglassThemeStyle.classicAmber:
        return 'Turned walnut, clear rounded glass and fine golden sand.';
      case HourglassThemeStyle.ocean:
        return 'Brushed silver rods, pale blue teardrop glass and shell sand.';
      case HourglassThemeStyle.forest:
        return 'Rope-bound bamboo, short wide bulbs and coarse moss sand.';
      case HourglassThemeStyle.rose:
        return 'Curved rose gold arms, blush glass and shimmering pink sand.';
      case HourglassThemeStyle.obsidian:
        return 'Gold-edged black metal, straight smoky bulbs and dark sand.';
      case HourglassThemeStyle.royal:
        return 'Carved brass columns, stepped marble bases and purple sand.';
    }
  }
}

HourglassThemeStyle _parseHourglassTheme(String? raw) {
  switch (raw) {
    case 'classicAmber':
    case 'classicHourglass':
    case 'goldenHourglass':
    case 'vintageHourglass':
      return HourglassThemeStyle.classicAmber;
    case 'ocean':
    case 'minimalistHourglass':
    case 'oceanBlueHourglass':
      return HourglassThemeStyle.ocean;
    case 'forest':
    case 'woodenRusticHourglass':
      return HourglassThemeStyle.forest;
    case 'rose':
    case 'roseGoldHourglass':
      return HourglassThemeStyle.rose;
    case 'obsidian':
    case 'obsidianHourglass':
      return HourglassThemeStyle.obsidian;
    case 'royal':
      return HourglassThemeStyle.royal;
    default:
      return HourglassThemeStyle.classicAmber;
  }
}

/// Application-wide preferences stored in `app_settings`.
enum TimerVisualStyle { candle, hourglass }

extension TimerVisualStyleX on TimerVisualStyle {
  String get label {
    switch (this) {
      case TimerVisualStyle.candle:
        return 'Candle';
      case TimerVisualStyle.hourglass:
        return 'Hourglass';
    }
  }
}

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
    this.candleTheme = CandleThemeStyle.classic,
    this.timerVisualStyle = TimerVisualStyle.candle,
    this.hourglassTheme = HourglassThemeStyle.classicAmber,
    this.colorTheme = AppColorTheme.candleAmber,
    this.customAccentColorValue,
    this.fontFamily = AppFontFamily.system,
    this.textScale = AppTextScale.medium,
    this.hourglassSandColor = HourglassSandColor.matchTheme,
    this.hourglassFrameStyle = HourglassFrameStyle.matchTheme,
    this.hourglassParticlesEnabled = true,
    this.keepScreenOn = false,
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
  final TimerVisualStyle timerVisualStyle;
  final HourglassThemeStyle hourglassTheme;
  final AppColorTheme colorTheme;
  final int? customAccentColorValue;
  final AppFontFamily fontFamily;
  final AppTextScale textScale;
  final HourglassSandColor hourglassSandColor;
  final HourglassFrameStyle hourglassFrameStyle;
  final bool hourglassParticlesEnabled;
  final bool keepScreenOn;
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
    TimerVisualStyle? timerVisualStyle,
    HourglassThemeStyle? hourglassTheme,
    AppColorTheme? colorTheme,
    int? customAccentColorValue,
    bool clearCustomAccentColor = false,
    AppFontFamily? fontFamily,
    AppTextScale? textScale,
    HourglassSandColor? hourglassSandColor,
    HourglassFrameStyle? hourglassFrameStyle,
    bool? hourglassParticlesEnabled,
    bool? keepScreenOn,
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
      focusDurationMinutes: (focusDurationMinutes ?? this.focusDurationMinutes)
          .clamp(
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
      timerVisualStyle: timerVisualStyle ?? this.timerVisualStyle,
      hourglassTheme: hourglassTheme ?? this.hourglassTheme,
      colorTheme: colorTheme ?? this.colorTheme,
      customAccentColorValue: clearCustomAccentColor
          ? null
          : (customAccentColorValue ?? this.customAccentColorValue),
      fontFamily: fontFamily ?? this.fontFamily,
      textScale: textScale ?? this.textScale,
      hourglassSandColor: hourglassSandColor ?? this.hourglassSandColor,
      hourglassFrameStyle: hourglassFrameStyle ?? this.hourglassFrameStyle,
      hourglassParticlesEnabled:
          hourglassParticlesEnabled ?? this.hourglassParticlesEnabled,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      focusCycleCount: (focusCycleCount ?? this.focusCycleCount).clamp(
        0,
        1 << 30,
      ),
      goalNotifiedOn: clearGoalNotifiedOn
          ? null
          : (goalNotifiedOn ?? this.goalNotifiedOn),
    );
  }

  Map<String, String> toSettingEntries() {
    final entries = <String, String>{
      AppConstants.keyThemeMode: themeMode.name,
      AppConstants.keyDefaultPresetId: defaultPresetId,
      AppConstants.keyDailyFocusGoal: dailyFocusGoalSeconds.toString(),
      AppConstants.keyStartOfWeek: startOfWeek.name,
      AppConstants.keyFocusDuration: focusDurationMinutes.toString(),
      AppConstants.keyShortBreakDuration: shortBreakDurationMinutes.toString(),
      AppConstants.keyLongBreakDuration: longBreakDurationMinutes.toString(),
      AppConstants.keyLongBreakInterval: longBreakInterval.toString(),
      AppConstants.keyAutoStartBreaks: autoStartBreaks.toString(),
      AppConstants.keyAutoStartFocus: autoStartFocus.toString(),
      AppConstants.keySoundEffects: soundEffects.toString(),
      AppConstants.keyVibration: vibration.toString(),
      AppConstants.keyNotificationsEnabled: notificationsEnabled.toString(),
      AppConstants.keyCompletionNotifications: completionNotifications
          .toString(),
      AppConstants.keyDailyGoalNotifications: dailyGoalNotifications.toString(),
      AppConstants.keyCandleAnimation: candleAnimation.name,
      AppConstants.keyCandleTheme: candleTheme.name,
      AppConstants.keyTimerVisualStyle: timerVisualStyle.name,
      AppConstants.keyHourglassTheme: hourglassTheme.name,
      AppConstants.keyColorTheme: colorTheme.name,
      AppConstants.keyFontFamily: fontFamily.name,
      AppConstants.keyTextScale: textScale.name,
      AppConstants.keyHourglassSandColor: hourglassSandColor.name,
      AppConstants.keyHourglassFrameStyle: hourglassFrameStyle.name,
      AppConstants.keyHourglassParticles: hourglassParticlesEnabled.toString(),
      AppConstants.keyKeepScreenOn: keepScreenOn.toString(),
      AppConstants.keyFocusCycleCount: focusCycleCount.toString(),
    };
    if (customAccentColorValue != null) {
      entries[AppConstants.keyCustomAccentColor] = customAccentColorValue
          .toString();
    }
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
      defaultPresetId:
          values[AppConstants.keyDefaultPresetId] ??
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
      notificationsEnabled: boolValue(
        AppConstants.keyNotificationsEnabled,
        true,
      ),
      completionNotifications: boolValue(
        AppConstants.keyCompletionNotifications,
        true,
      ),
      dailyGoalNotifications: boolValue(
        AppConstants.keyDailyGoalNotifications,
        true,
      ),
      candleAnimation: CandleAnimation.values.firstWhere(
        (e) => e.name == values[AppConstants.keyCandleAnimation],
        orElse: () => CandleAnimation.gentle,
      ),
      candleTheme: _parseCandleTheme(values[AppConstants.keyCandleTheme]),
      timerVisualStyle: TimerVisualStyle.values.firstWhere(
        (e) => e.name == values[AppConstants.keyTimerVisualStyle],
        orElse: () => TimerVisualStyle.candle,
      ),
      hourglassTheme: _parseHourglassTheme(
        values[AppConstants.keyHourglassTheme],
      ),
      colorTheme: AppColorTheme.values.firstWhere(
        (e) => e.name == values[AppConstants.keyColorTheme],
        orElse: () => AppColorTheme.candleAmber,
      ),
      customAccentColorValue: int.tryParse(
        values[AppConstants.keyCustomAccentColor] ?? '',
      ),
      fontFamily: AppFontFamily.values.firstWhere(
        (e) => e.name == values[AppConstants.keyFontFamily],
        orElse: () => AppFontFamily.system,
      ),
      textScale: AppTextScale.values.firstWhere(
        (e) => e.name == values[AppConstants.keyTextScale],
        orElse: () => AppTextScale.medium,
      ),
      hourglassSandColor: HourglassSandColor.values.firstWhere(
        (e) => e.name == values[AppConstants.keyHourglassSandColor],
        orElse: () => HourglassSandColor.matchTheme,
      ),
      hourglassFrameStyle: HourglassFrameStyle.values.firstWhere(
        (e) => e.name == values[AppConstants.keyHourglassFrameStyle],
        orElse: () => HourglassFrameStyle.matchTheme,
      ),
      hourglassParticlesEnabled: boolValue(
        AppConstants.keyHourglassParticles,
        true,
      ),
      keepScreenOn: boolValue(AppConstants.keyKeepScreenOn, false),
      focusCycleCount: boundedInt(
        AppConstants.keyFocusCycleCount,
        0,
        0,
        1 << 30,
      ),
      goalNotifiedOn: values[AppConstants.keyGoalNotifiedOn],
    );
  }
}
