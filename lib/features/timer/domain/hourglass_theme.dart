import 'package:flutter/painting.dart';

import 'package:focus/features/settings/domain/app_settings.dart';

/// Visual configuration for a realistic hourglass theme.
class HourglassThemeData {
  const HourglassThemeData({
    required this.label,
    required this.frameTop,
    required this.frameMid,
    required this.frameBottom,
    required this.frameDark,
    required this.hasSupports,
    required this.sand,
    required this.sandDark,
    required this.sandHighlight,
    required this.sandShadow,
    required this.accent,
    required this.glassTint,
    required this.glassAlpha,
    required this.edgeColor,
  });

  final String label;
  final Color frameTop;
  final Color frameMid;
  final Color frameBottom;
  final Color frameDark;
  final bool hasSupports;
  final Color sand;
  final Color sandDark;
  final Color sandHighlight;
  final Color sandShadow;
  final Color accent;
  final Color glassTint;
  final double glassAlpha;
  final Color edgeColor;

  static const List<HourglassThemeData> values = <HourglassThemeData>[
    HourglassThemeData(
      label: 'Classic Hourglass',
      frameTop: Color(0xFF8B6A4A),
      frameMid: Color(0xFF6B4A32),
      frameBottom: Color(0xFF8B6A4A),
      frameDark: Color(0xFF3E2A1A),
      hasSupports: true,
      sand: Color(0xFFD4A55A),
      sandDark: Color(0xFFB9823C),
      sandHighlight: Color(0xFFF2D79B),
      sandShadow: Color(0xFF7A5226),
      accent: Color(0xFFE6A756),
      glassTint: Color(0xFFFFFFFF),
      glassAlpha: 0.10,
      edgeColor: Color(0xFFFFFFFF),
    ),
    HourglassThemeData(
      label: 'Luxury Golden Hourglass',
      frameTop: Color(0xFFD4AF37),
      frameMid: Color(0xFF9C7A1E),
      frameBottom: Color(0xFFD4AF37),
      frameDark: Color(0xFF6E5410),
      hasSupports: true,
      sand: Color(0xFFE7C66A),
      sandDark: Color(0xFFC89A2E),
      sandHighlight: Color(0xFFFFEEA8),
      sandShadow: Color(0xFF8A6518),
      accent: Color(0xFFFFD166),
      glassTint: Color(0xFFFFFFFF),
      glassAlpha: 0.12,
      edgeColor: Color(0xFFFFFFFF),
    ),
    HourglassThemeData(
      label: 'Vintage Hourglass',
      frameTop: Color(0xFF7A5433),
      frameMid: Color(0xFF5C3E24),
      frameBottom: Color(0xFF7A5433),
      frameDark: Color(0xFF3A2517),
      hasSupports: true,
      sand: Color(0xFFD2B48C),
      sandDark: Color(0xFFB28A5A),
      sandHighlight: Color(0xFFF0DEBE),
      sandShadow: Color(0xFF6E4B2F),
      accent: Color(0xFFC79A6B),
      glassTint: Color(0xFFF5E9D7),
      glassAlpha: 0.14,
      edgeColor: Color(0xFFFFFFFF),
    ),
    HourglassThemeData(
      label: 'Modern Minimalist',
      frameTop: Color(0xFF9E9EA6),
      frameMid: Color(0xFF7E7E86),
      frameBottom: Color(0xFF9E9EA6),
      frameDark: Color(0xFF4A4A50),
      hasSupports: false,
      sand: Color(0xFFCFCFCF),
      sandDark: Color(0xFF9A9AA2),
      sandHighlight: Color(0xFFF2F2F2),
      sandShadow: Color(0xFF6A6A72),
      accent: Color(0xFF9FB0C3),
      glassTint: Color(0xFFFFFFFF),
      glassAlpha: 0.16,
      edgeColor: Color(0xFFFFFFFF),
    ),
    HourglassThemeData(
      label: 'Black Obsidian',
      frameTop: Color(0xFF2A2A32),
      frameMid: Color(0xFF101014),
      frameBottom: Color(0xFF2A2A32),
      frameDark: Color(0xFF000000),
      hasSupports: true,
      sand: Color(0xFF7A7A86),
      sandDark: Color(0xFF4A4A54),
      sandHighlight: Color(0xFFC8C8D2),
      sandShadow: Color(0xFF1E1E24),
      accent: Color(0xFF8E9AAF),
      glassTint: Color(0xFF2B2B33),
      glassAlpha: 0.20,
      edgeColor: Color(0xFF9AA0B0),
    ),
    HourglassThemeData(
      label: 'Rose Gold',
      frameTop: Color(0xFFD98CA7),
      frameMid: Color(0xFFC4708F),
      frameBottom: Color(0xFFD98CA7),
      frameDark: Color(0xFF8A4A60),
      hasSupports: true,
      sand: Color(0xFFE8B7A8),
      sandDark: Color(0xFFC9897A),
      sandHighlight: Color(0xFFFBE0D6),
      sandShadow: Color(0xFF8A5A52),
      accent: Color(0xFFF0B8C8),
      glassTint: Color(0xFFFFFFFF),
      glassAlpha: 0.12,
      edgeColor: Color(0xFFFFE4EC),
    ),
    HourglassThemeData(
      label: 'Ocean Blue',
      frameTop: Color(0xFF5B9BD5),
      frameMid: Color(0xFF3A6FA3),
      frameBottom: Color(0xFF5B9BD5),
      frameDark: Color(0xFF1F4E6E),
      hasSupports: true,
      sand: Color(0xFF9FD7E5),
      sandDark: Color(0xFF5FAFC4),
      sandHighlight: Color(0xFFD8F4FA),
      sandShadow: Color(0xFF2F6E86),
      accent: Color(0xFF9AD4E0),
      glassTint: Color(0xFFEAF6FF),
      glassAlpha: 0.14,
      edgeColor: Color(0xFFFFFFFF),
    ),
    HourglassThemeData(
      label: 'Wooden Rustic',
      frameTop: Color(0xFFA07850),
      frameMid: Color(0xFF6B4A2F),
      frameBottom: Color(0xFFA07850),
      frameDark: Color(0xFF3E2A1A),
      hasSupports: true,
      sand: Color(0xFFDDBB78),
      sandDark: Color(0xFFB98A4A),
      sandHighlight: Color(0xFFF5E2B2),
      sandShadow: Color(0xFF7A5630),
      accent: Color(0xFFD9B26B),
      glassTint: Color(0xFFF5E9D7),
      glassAlpha: 0.12,
      edgeColor: Color(0xFFFFFFFF),
    ),
  ];

  static HourglassThemeData forStyle(HourglassThemeStyle style) {
    switch (style) {
      case HourglassThemeStyle.classicHourglass:
        return values[0];
      case HourglassThemeStyle.goldenHourglass:
        return values[1];
      case HourglassThemeStyle.vintageHourglass:
        return values[2];
      case HourglassThemeStyle.minimalistHourglass:
        return values[3];
      case HourglassThemeStyle.obsidianHourglass:
        return values[4];
      case HourglassThemeStyle.roseGoldHourglass:
        return values[5];
      case HourglassThemeStyle.oceanBlueHourglass:
        return values[6];
      case HourglassThemeStyle.woodenRusticHourglass:
        return values[7];
    }
  }

  HourglassThemeData withOverrides({
    HourglassSandColor sandColor = HourglassSandColor.golden,
    HourglassFrameStyle frameStyle = HourglassFrameStyle.wood,
    Color? accent,
  }) {
    Color sand = this.sand;
    Color sandDark = this.sandDark;
    Color sandHighlight = this.sandHighlight;
    Color sandShadow = this.sandShadow;
    switch (sandColor) {
      case HourglassSandColor.golden:
        sand = const Color(0xFFD4A55A);
        sandDark = const Color(0xFFB9823C);
        sandHighlight = const Color(0xFFF2D79B);
        sandShadow = const Color(0xFF7A5226);
        break;
      case HourglassSandColor.white:
        sand = const Color(0xFFE8E6E1);
        sandDark = const Color(0xFFCFCBC2);
        sandHighlight = const Color(0xFFFFFFFF);
        sandShadow = const Color(0xFF9A9690);
        break;
      case HourglassSandColor.redDesert:
        sand = const Color(0xFFD07A5A);
        sandDark = const Color(0xFFB85A3E);
        sandHighlight = const Color(0xFFF2B39A);
        sandShadow = const Color(0xFF7A3A28);
        break;
      case HourglassSandColor.blackVolcanic:
        sand = const Color(0xFF5A5A62);
        sandDark = const Color(0xFF3A3A42);
        sandHighlight = const Color(0xFF9A9AA4);
        sandShadow = const Color(0xFF1E1E24);
        break;
      case HourglassSandColor.matchTheme:
        // keep theme's own sand palette, but tint toward accent when provided
        if (accent != null) {
          sand = Color.lerp(this.sand, accent, 0.35)!;
          sandDark = Color.lerp(this.sandDark, accent, 0.25)!;
          sandHighlight = Color.lerp(this.sandHighlight, accent, 0.15)!;
        }
        break;
    }

    Color frameTop = this.frameTop;
    Color frameMid = this.frameMid;
    Color frameBottom = this.frameBottom;
    Color frameDark = this.frameDark;
    bool hasSupports = this.hasSupports;
    switch (frameStyle) {
      case HourglassFrameStyle.wood:
        frameTop = const Color(0xFFA07850);
        frameMid = const Color(0xFF6B4A2F);
        frameBottom = const Color(0xFFA07850);
        frameDark = const Color(0xFF3E2A1A);
        hasSupports = true;
        break;
      case HourglassFrameStyle.metal:
        frameTop = const Color(0xFFB0B4BA);
        frameMid = const Color(0xFF7A8088);
        frameBottom = const Color(0xFFB0B4BA);
        frameDark = const Color(0xFF4A4E54);
        hasSupports = true;
        break;
      case HourglassFrameStyle.minimal:
        frameTop = this.frameTop;
        frameMid = this.frameMid;
        frameBottom = this.frameBottom;
        frameDark = this.frameDark;
        hasSupports = false;
        break;
    }

    return HourglassThemeData(
      label: label,
      frameTop: frameTop,
      frameMid: frameMid,
      frameBottom: frameBottom,
      frameDark: frameDark,
      hasSupports: hasSupports,
      sand: sand,
      sandDark: sandDark,
      sandHighlight: sandHighlight,
      sandShadow: sandShadow,
      accent: accent ?? this.accent,
      glassTint: glassTint,
      glassAlpha: glassAlpha,
      edgeColor: edgeColor,
    );
  }
}
