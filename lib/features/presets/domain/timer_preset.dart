import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/validators.dart';

/// A saved timer configuration. System presets cannot be deleted.
class TimerPreset {
  const TimerPreset({
    required this.id,
    required this.name,
    required this.focusDuration,
    required this.shortBreakDuration,
    required this.longBreakDuration,
    required this.longBreakInterval,
    required this.isDefault,
    required this.isSystem,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int focusDuration; // minutes
  final int shortBreakDuration; // minutes
  final int longBreakDuration; // minutes
  final int longBreakInterval; // completed focus sessions
  final bool isDefault;
  final bool isSystem;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get summary =>
      '$focusDuration / $shortBreakDuration / $longBreakDuration';

  TimerPreset copyWith({
    String? id,
    String? name,
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    int? longBreakInterval,
    bool? isDefault,
    bool? isSystem,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimerPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      longBreakInterval: longBreakInterval ?? this.longBreakInterval,
      isDefault: isDefault ?? this.isDefault,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Validates all preset fields; returns null when valid.
  String? validate() {
    final nameError = ValidatorsX.presetName(name);
    if (nameError != null) return nameError;
    if (focusDuration < AppConstants.minDurationMinutes ||
        focusDuration > AppConstants.maxDurationMinutes) {
      return 'Focus duration is out of range';
    }
    if (shortBreakDuration < AppConstants.minDurationMinutes ||
        shortBreakDuration > AppConstants.maxDurationMinutes) {
      return 'Short break duration is out of range';
    }
    if (longBreakDuration < AppConstants.minDurationMinutes ||
        longBreakDuration > AppConstants.maxDurationMinutes) {
      return 'Long break duration is out of range';
    }
    if (longBreakInterval < AppConstants.minLongBreakInterval ||
        longBreakInterval > AppConstants.maxLongBreakInterval) {
      return 'Long break interval is out of range';
    }
    return null;
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'name': name,
    'focus_duration': focusDuration,
    'short_break_duration': shortBreakDuration,
    'long_break_duration': longBreakDuration,
    'long_break_interval': longBreakInterval,
    'is_default': isDefault ? 1 : 0,
    'is_system': isSystem ? 1 : 0,
    'created_at': DateUtilsX.utcIso(createdAt),
    'updated_at': DateUtilsX.utcIso(updatedAt),
  };

  factory TimerPreset.fromMap(Map<String, Object?> map) {
    return TimerPreset(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Custom',
      focusDuration:
          (map['focus_duration'] as num?)?.toInt() ??
          AppConstants.defaultFocusMinutes,
      shortBreakDuration:
          (map['short_break_duration'] as num?)?.toInt() ??
          AppConstants.defaultShortBreakMinutes,
      longBreakDuration:
          (map['long_break_duration'] as num?)?.toInt() ??
          AppConstants.defaultLongBreakMinutes,
      longBreakInterval:
          (map['long_break_interval'] as num?)?.toInt() ??
          AppConstants.defaultLongBreakInterval,
      isDefault: (map['is_default'] as num?)?.toInt() == 1,
      isSystem: (map['is_system'] as num?)?.toInt() == 1,
      createdAt: DateUtilsX.parseUtc(
        map['created_at'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      updatedAt: DateUtilsX.parseUtc(
        map['updated_at'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  /// Built-in presets installed on first launch.
  static List<TimerPreset> systemPresets(DateTime now) {
    return <TimerPreset>[
      TimerPreset(
        id: AppConstants.presetClassicId,
        name: 'Classic Pomodoro',
        focusDuration: 25,
        shortBreakDuration: 5,
        longBreakDuration: 15,
        longBreakInterval: 4,
        isDefault: true,
        isSystem: true,
        createdAt: now,
        updatedAt: now,
      ),
      TimerPreset(
        id: AppConstants.presetDeepWorkId,
        name: 'Deep Work',
        focusDuration: 50,
        shortBreakDuration: 10,
        longBreakDuration: 20,
        longBreakInterval: 4,
        isDefault: false,
        isSystem: true,
        createdAt: now,
        updatedAt: now,
      ),
      TimerPreset(
        id: AppConstants.presetStudyId,
        name: 'Study Mode',
        focusDuration: 45,
        shortBreakDuration: 10,
        longBreakDuration: 15,
        longBreakInterval: 3,
        isDefault: false,
        isSystem: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
