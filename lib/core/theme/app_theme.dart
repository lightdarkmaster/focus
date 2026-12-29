import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/theme/app_typography.dart';

/// Builds the light and dark Material themes for Candle Focus.
abstract final class AppTheme {
  static ThemeData light({
    Color? accent,
    String? fontFamily,
    double textScale = 1.0,
    bool amoled = false,
  }) => _build(
    isDark: false,
    accent: accent,
    fontFamily: fontFamily,
    textScale: textScale,
    amoled: amoled,
  );
  static ThemeData dark({
    Color? accent,
    String? fontFamily,
    double textScale = 1.0,
    bool amoled = false,
  }) => _build(
    isDark: true,
    accent: accent,
    fontFamily: fontFamily,
    textScale: textScale,
    amoled: amoled,
  );

  static ThemeData _build({
    required bool isDark,
    Color? accent,
    String? fontFamily,
    double textScale = 1.0,
    bool amoled = false,
  }) {
    final background = isDark
        ? (amoled ? const Color(0xFF000000) : AppColors.darkBackground)
        : AppColors.lightBackground;
    final secondaryBackground = isDark
        ? AppColors.darkSecondaryBackground
        : AppColors.lightSecondaryBackground;
    final surface = isDark
        ? (amoled ? const Color(0xFF0A0A0A) : AppColors.darkSurface)
        : AppColors.lightSurface;
    final primary =
        accent ?? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary);
    final secondary = accent != null
        ? Color.lerp(accent, isDark ? Colors.white : Colors.black, 0.15)!
        : (isDark ? AppColors.darkSecondary : AppColors.lightSecondary);
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final success = isDark ? AppColors.darkSuccess : AppColors.lightSuccess;
    final error = isDark ? AppColors.darkError : AppColors.lightError;

    final scheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: isDark ? AppColors.darkBackground : Colors.white,
      secondary: secondary,
      onSecondary: Colors.white,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
    );

    final palette = AppPalette(
      secondaryBackground: secondaryBackground,
      border: isDark
          ? Colors.white.withValues(alpha: 0.10)
          : AppColors.lightText.withValues(alpha: 0.10),
      candleGlow: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
          .withValues(alpha: isDark ? 0.28 : 0.16),
      shadow: isDark
          ? Colors.black.withValues(alpha: 0.35)
          : const Color(0xFF5A4630).withValues(alpha: 0.10),
      success: success,
      error: error,
      isDark: isDark,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: AppTypography.build(
        text,
        muted,
        fontFamily: fontFamily,
        scale: textScale,
      ),
      iconTheme: IconThemeData(color: text, size: 22),
      dividerTheme: DividerThemeData(
        color: palette.border,
        space: 1,
        thickness: 1,
      ),
      cardTheme: CardThemeData(
        color: surface.withValues(alpha: isDark ? 0.72 : 0.82),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.62),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: muted.withValues(alpha: 0.75)),
        labelStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: palette.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: text),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : muted.withValues(alpha: 0.6),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary
              : secondaryBackground,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary.withValues(alpha: 0.0)
              : palette.border,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        thumbColor: primary,
        inactiveTrackColor: primary.withValues(alpha: isDark ? 0.22 : 0.18),
        overlayColor: primary.withValues(alpha: 0.15),
        trackHeight: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.55),
        selectedColor: primary.withValues(alpha: isDark ? 0.22 : 0.16),
        labelStyle: TextStyle(color: text, fontSize: 12),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        checkmarkColor: primary,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark ? const Color(0xF02A2725) : const Color(0xF7FFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
        elevation: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: isDark ? 0.18 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? primary : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? primary : muted,
            size: 22,
          ),
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background.withValues(alpha: 0.0),
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.build(text, muted).titleLarge,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarDividerColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarDividerColor: Colors.transparent,
              ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? const Color(0xF2262321)
            : const Color(0xF7FFFFFF),
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? const Color(0xF2292624)
            : const Color(0xFAFFFCF8),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.border),
        ),
        titleTextStyle: AppTypography.build(text, muted).titleLarge,
        contentTextStyle: AppTypography.build(text, muted).bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xF035322F)
            : const Color(0xF23A332C),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: <ThemeExtension<dynamic>>[palette],
      splashFactory: InkSparkle.splashFactory,
    );
    return base;
  }
}
