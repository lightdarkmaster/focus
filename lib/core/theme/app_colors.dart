import 'package:material_ui/material_ui.dart';

/// Brand palette inspired by warm candlelight.
abstract final class AppColors {
  // Dark theme
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSecondaryBackground = Color(0xFF1C1B1A);
  static const Color darkSurface = Color(0xFF252321);
  static const Color darkPrimary = Color(0xFFE6A756);
  static const Color darkSecondary = Color(0xFFC98245);
  static const Color darkText = Color(0xFFF5F0E8);
  static const Color darkMutedText = Color(0xFFA9A39A);
  static const Color darkSuccess = Color(0xFF8BAF83);
  static const Color darkError = Color(0xFFD97870);

  // Light theme
  static const Color lightBackground = Color(0xFFFAF7F1);
  static const Color lightSecondaryBackground = Color(0xFFF1EAE0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFFC98245);
  static const Color lightSecondary = Color(0xFFA96A36);
  static const Color lightText = Color(0xFF302820);
  static const Color lightMutedText = Color(0xFF82796E);
  static const Color lightSuccess = Color(0xFF6F9468);
  static const Color lightError = Color(0xFFC45E56);

  // Shared accents
  static const Color flameCore = Color(0xFFFFE7AE);
  static const Color flameMid = Color(0xFFF5B455);
  static const Color flameOuter = Color(0xFFE07B39);
  static const Color candleWax = Color(0xFFF3E7D3);
  static const Color candleWaxDark = Color(0xFFD8C4A6);
}

/// Additional semantic colors exposed through [ThemeExtension].
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.secondaryBackground,
    required this.border,
    required this.candleGlow,
    required this.shadow,
    required this.success,
    required this.error,
    required this.isDark,
  });

  final Color secondaryBackground;
  final Color border;
  final Color candleGlow;
  final Color shadow;
  final Color success;
  final Color error;
  final bool isDark;

  @override
  AppPalette copyWith({
    Color? secondaryBackground,
    Color? border,
    Color? candleGlow,
    Color? shadow,
    Color? success,
    Color? error,
    bool? isDark,
  }) {
    return AppPalette(
      secondaryBackground: secondaryBackground ?? this.secondaryBackground,
      border: border ?? this.border,
      candleGlow: candleGlow ?? this.candleGlow,
      shadow: shadow ?? this.shadow,
      success: success ?? this.success,
      error: error ?? this.error,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  ThemeExtension<AppPalette> lerp(
    covariant ThemeExtension<AppPalette>? other,
    double t,
  ) {
    if (other is! AppPalette) return this;
    return AppPalette(
      secondaryBackground: Color.lerp(
        secondaryBackground,
        other.secondaryBackground,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      candleGlow: Color.lerp(candleGlow, other.candleGlow, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>()!;
}
