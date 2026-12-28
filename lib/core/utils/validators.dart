import 'package:focus/core/constants/app_constants.dart';

/// Input validation for user-entered data. Returns null when valid.
abstract final class ValidatorsX {
  static String? noteTitle(String? value) {
    final title = (value ?? '').trim();
    if (title.isEmpty) return 'Please enter a title';
    if (title.length > AppConstants.maxNoteTitleLength) {
      return 'Title must be ${AppConstants.maxNoteTitleLength} characters or fewer';
    }
    return null;
  }

  static String? noteContent(String? value) {
    final content = value ?? '';
    if (content.trim().isEmpty) return 'Please write something';
    if (content.length > AppConstants.maxNoteContentLength) {
      return 'Note is too long (${AppConstants.maxNoteContentLength} characters max)';
    }
    return null;
  }

  static String? presetName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Please enter a preset name';
    if (name.length > AppConstants.maxPresetNameLength) {
      return 'Name must be ${AppConstants.maxPresetNameLength} characters or fewer';
    }
    return null;
  }

  static String? minutes(String? value, String label) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null) return 'Enter a number for $label';
    if (parsed < AppConstants.minDurationMinutes ||
        parsed > AppConstants.maxDurationMinutes) {
      return '$label must be between ${AppConstants.minDurationMinutes} and '
          '${AppConstants.maxDurationMinutes} minutes';
    }
    return null;
  }

  static String? interval(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null) return 'Enter a number for the long break interval';
    if (parsed < AppConstants.minLongBreakInterval ||
        parsed > AppConstants.maxLongBreakInterval) {
      return 'Interval must be between ${AppConstants.minLongBreakInterval} '
          'and ${AppConstants.maxLongBreakInterval}';
    }
    return null;
  }

  static String? dailyGoalMinutes(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null) return 'Enter a number for the daily goal';
    if (parsed < AppConstants.minDailyGoalMinutes ||
        parsed > AppConstants.maxDailyGoalMinutes) {
      return 'Goal must be between ${AppConstants.minDailyGoalMinutes} and '
          '${AppConstants.maxDailyGoalMinutes} minutes';
    }
    return null;
  }
}
