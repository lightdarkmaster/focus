import 'package:material_ui/material_ui.dart';

/// Consistent type scale and specialized timer typography.
abstract final class AppTypography {
  static const double timerDisplay = 60;
  static const double compactTimer = 44;
  static const double heading = 26;
  static const double title = 20;
  static const double subtitle = 16;
  static const double body = 14;
  static const double caption = 12;

  static TextTheme build(Color text, Color muted) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: timerDisplay,
        fontWeight: FontWeight.w300,
        color: text,
        letterSpacing: -2,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
      displayMedium: TextStyle(
        fontSize: heading,
        fontWeight: FontWeight.w600,
        color: text,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: title,
        fontWeight: FontWeight.w600,
        color: text,
        letterSpacing: -0.3,
      ),
      titleMedium: TextStyle(
        fontSize: subtitle,
        fontWeight: FontWeight.w600,
        color: text,
      ),
      titleSmall: TextStyle(
        fontSize: body,
        fontWeight: FontWeight.w600,
        color: text,
        letterSpacing: 0.2,
      ),
      bodyLarge: TextStyle(fontSize: subtitle, color: text, height: 1.45),
      bodyMedium: TextStyle(fontSize: body, color: text, height: 1.5),
      bodySmall: TextStyle(fontSize: caption, color: muted, height: 1.4),
      labelLarge: TextStyle(
        fontSize: body,
        fontWeight: FontWeight.w600,
        color: text,
        letterSpacing: 0.3,
      ),
      labelMedium: TextStyle(
        fontSize: caption,
        fontWeight: FontWeight.w600,
        color: muted,
        letterSpacing: 0.6,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: muted,
        letterSpacing: 0.8,
      ),
    );
  }

  /// Timer digits use tabular figures so width never jumps while counting.
  static TextStyle timerDigits(Color color, {double size = timerDisplay}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w300,
        color: color,
        letterSpacing: -1.5,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );
}
