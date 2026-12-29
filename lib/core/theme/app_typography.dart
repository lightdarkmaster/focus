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

  static TextTheme build(
    Color text,
    Color muted, {
    String? fontFamily,
    double scale = 1.0,
  }) {
    TextStyle s(
      double size, {
      FontWeight? weight,
      Color? c,
      double? letterSpacing,
      double? height,
      List<FontFeature>? features,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size * scale,
        fontWeight: weight,
        color: c ?? text,
        letterSpacing: letterSpacing,
        height: height,
        fontFeatures: features,
      );
    }

    return TextTheme(
      displayLarge: s(
        timerDisplay,
        weight: FontWeight.w300,
        letterSpacing: -2,
        features: const <FontFeature>[FontFeature.tabularFigures()],
      ),
      displayMedium: s(heading, weight: FontWeight.w600, letterSpacing: -0.5),
      titleLarge: s(title, weight: FontWeight.w600, letterSpacing: -0.3),
      titleMedium: s(subtitle, weight: FontWeight.w600),
      titleSmall: s(body, weight: FontWeight.w600, letterSpacing: 0.2),
      bodyLarge: s(subtitle, height: 1.45),
      bodyMedium: s(body, height: 1.5),
      bodySmall: s(caption, c: muted, height: 1.4),
      labelLarge: s(body, weight: FontWeight.w600, letterSpacing: 0.3),
      labelMedium: s(
        caption,
        weight: FontWeight.w600,
        c: muted,
        letterSpacing: 0.6,
      ),
      labelSmall: s(11, weight: FontWeight.w500, c: muted, letterSpacing: 0.8),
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
