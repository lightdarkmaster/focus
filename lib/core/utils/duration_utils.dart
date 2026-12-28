/// Formatting helpers for durations of seconds.
abstract final class DurationUtilsX {
  static String clock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final minutes = (safe % 3600) ~/ 60;
    final seconds = safe % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mm:$ss';
    return '$mm:$ss';
  }

  /// Compact human-readable label, e.g. "1h 25m" or "12m 30s".
  static String compact(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    if (safe == 0) return '0m';
    final hours = safe ~/ 3600;
    final minutes = (safe % 3600) ~/ 60;
    final seconds = safe % 60;
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    if (minutes > 0) {
      return seconds > 0 && minutes < 5
          ? '${minutes}m ${seconds}s'
          : '${minutes}m';
    }
    return '${seconds}s';
  }

  /// Hours with one decimal for analytics totals, e.g. "2.4h".
  static String hours(int totalSeconds) =>
      '${(totalSeconds / 3600).toStringAsFixed(1)}h';

  static String minutesLabel(int minutes) => '$minutes min';

  static int clampMinutes(int value, {required int min, required int max}) =>
      value < min ? min : (value > max ? max : value);

  static double percentage(int part, int total) {
    if (total <= 0) return 0;
    return (part / total * 100).clamp(0.0, 100.0);
  }
}
