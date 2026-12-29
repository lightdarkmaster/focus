import 'package:flutter/painting.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/timer_session.dart';

/// Physical candle body silhouette.
enum CandleShape {
  tallTaper,
  widePillarWavy,
  soyJar,
  roseSculpted,
  hexColumn,
  candleCluster,
}

/// Physical holder / base supporting the candle(s).
enum CandleHolderStyle {
  brassCandlestick,
  slateDishWithPebbles,
  amberJarWithLid,
  porcelainSaucer,
  marbleBlock,
  silverCandelabrum,
}

/// Shape and character of the burning flame.
enum CandleFlameStyle {
  teardrop,
  steadyBlueBase,
  cracklingWide,
  softSmall,
  tallNarrow,
  cluster,
}

/// How wax runs down this candle's body.
enum CandleDripStyle {
  smoothRibbons,
  thickPillarRuns,
  lightSoyBeads,
  petalGlaze,
  tarHexRuns,
  longTaperRuns,
}

enum CandleWaxTexture {
  smoothIvory,
  coolPillar,
  soySpeckled,
  layeredPetal,
  matteHex,
  glossyPurple,
}

class CandleDripBehavior {
  const CandleDripBehavior({
    required this.style,
    required this.count,
    required this.startProgress,
    required this.maxLength,
    required this.width,
    required this.gravityExponent,
    required this.hardening,
    required this.seed,
  });

  final CandleDripStyle style;
  final int count;
  final double startProgress;
  final double maxLength;
  final double width;
  final double gravityExponent;
  final double hardening;
  final int seed;
}

class CandleHolderPalette {
  const CandleHolderPalette({
    required this.light,
    required this.mid,
    required this.dark,
    required this.highlight,
    required this.edge,
    required this.secondaryLight,
    required this.secondaryMid,
    required this.secondaryDark,
    required this.secondaryHighlight,
  });

  final Color light;
  final Color mid;
  final Color dark;
  final Color highlight;
  final Color edge;
  final Color secondaryLight;
  final Color secondaryMid;
  final Color secondaryDark;
  final Color secondaryHighlight;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CandleHolderPalette &&
            other.light == light &&
            other.mid == mid &&
            other.dark == dark &&
            other.highlight == highlight &&
            other.edge == edge &&
            other.secondaryLight == secondaryLight &&
            other.secondaryMid == secondaryMid &&
            other.secondaryDark == secondaryDark &&
            other.secondaryHighlight == secondaryHighlight;
  }

  @override
  int get hashCode => Object.hash(
    light,
    mid,
    dark,
    highlight,
    edge,
    secondaryLight,
    secondaryMid,
    secondaryDark,
    secondaryHighlight,
  );
}

/// Complete visual configuration for one physical candle design.
///
/// The model owns candle shape, holder style, wax colors, flame style and drip
/// behavior. The painter anchors flames, pools and drips to each theme's shape
/// from these fields.
class CandleTheme {
  const CandleTheme({
    required this.style,
    required this.label,
    required this.description,
    required this.shape,
    required this.holder,
    required this.flameStyle,
    required this.flameHeightFactor,
    required this.flameWidthFactor,
    required this.flameBlueBase,
    required this.flameCrackle,
    required this.flameSway,
    required this.dripBehavior,
    required this.waxTexture,
    required this.waxTextureStrength,
    required this.waxTop,
    required this.waxMid,
    required this.waxShadow,
    required this.waxHighlight,
    required this.drip,
    required this.pool,
    required this.wick,
    required this.wickCharred,
    required this.flameCore,
    required this.flameMid,
    required this.flameOuter,
    required this.flameHalo,
    required this.flameBlue,
    required this.glow,
    required this.backgroundGlow,
    required this.tableShadow,
    required this.holderPalette,
  });

  final CandleThemeStyle style;
  final String label;
  final String description;

  final CandleShape shape;
  final CandleHolderStyle holder;

  // Flame style and proportions.
  final CandleFlameStyle flameStyle;
  final double flameHeightFactor;
  final double flameWidthFactor;
  final bool flameBlueBase;
  final bool flameCrackle;
  final double flameSway;

  // Drip behavior anchored to the candle silhouette.
  final CandleDripBehavior dripBehavior;

  // Wax material.
  final CandleWaxTexture waxTexture;
  final double waxTextureStrength;
  final Color waxTop;
  final Color waxMid;
  final Color waxShadow;
  final Color waxHighlight;
  final Color drip;
  final Color pool;

  // Wick and flame colors.
  final Color wick;
  final Color wickCharred;
  final Color flameCore;
  final Color flameMid;
  final Color flameOuter;
  final Color flameHalo;
  final Color flameBlue;
  final Color glow;
  final Color backgroundGlow;
  final Color tableShadow;

  final CandleHolderPalette holderPalette;

  static CandleTheme forStyle(CandleThemeStyle style) {
    switch (style) {
      case CandleThemeStyle.classic:
        return classic;
      case CandleThemeStyle.ocean:
        return ocean;
      case CandleThemeStyle.forest:
        return forest;
      case CandleThemeStyle.rose:
        return rose;
      case CandleThemeStyle.obsidian:
        return obsidian;
      case CandleThemeStyle.royal:
        return royal;
    }
  }

  static const CandleTheme classic = CandleTheme(
    style: CandleThemeStyle.classic,
    label: 'Classic',
    description:
        'Tall ivory taper in a brass holder with a warm teardrop flame.',
    shape: CandleShape.tallTaper,
    holder: CandleHolderStyle.brassCandlestick,
    flameStyle: CandleFlameStyle.teardrop,
    flameHeightFactor: 1.15,
    flameWidthFactor: 0.30,
    flameBlueBase: false,
    flameCrackle: false,
    flameSway: 0.55,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.smoothRibbons,
      count: 3,
      startProgress: 0.08,
      maxLength: 0.30,
      width: 0.14,
      gravityExponent: 1.45,
      hardening: 0.75,
      seed: 11,
    ),
    waxTexture: CandleWaxTexture.smoothIvory,
    waxTextureStrength: 0.55,
    waxTop: Color(0xFFF7F0E2),
    waxMid: Color(0xFFEBDCC4),
    waxShadow: Color(0xFFC7B08B),
    waxHighlight: Color(0xFFFFFBF4),
    drip: Color(0xFFF2E6D0),
    pool: Color(0xFFE5D6BA),
    wick: Color(0xFF3A3128),
    wickCharred: Color(0xFF120E0A),
    flameCore: Color(0xFFFFF8D8),
    flameMid: Color(0xFFFFD177),
    flameOuter: Color(0xFFF08A35),
    flameHalo: Color(0xFFFFB65C),
    flameBlue: Color(0xFF6AA7D8),
    glow: Color(0xFFFFC86A),
    backgroundGlow: Color(0xFFE6A756),
    tableShadow: Color(0xFF1D130B),
    holderPalette: CandleHolderPalette(
      light: Color(0xFFE8C87A),
      mid: Color(0xFFB58A3A),
      dark: Color(0xFF6B4D1D),
      highlight: Color(0xFFFFF1BE),
      edge: Color(0xFF3F2C10),
      secondaryLight: Color(0xFFF0D796),
      secondaryMid: Color(0xFFC49A4A),
      secondaryDark: Color(0xFF7A5924),
      secondaryHighlight: Color(0xFFFFF8DB),
    ),
  );

  static const CandleTheme ocean = CandleTheme(
    style: CandleThemeStyle.ocean,
    label: 'Ocean',
    description:
        'Wide pale blue pillar with wavy rim on a slate dish with shells.',
    shape: CandleShape.widePillarWavy,
    holder: CandleHolderStyle.slateDishWithPebbles,
    flameStyle: CandleFlameStyle.steadyBlueBase,
    flameHeightFactor: 0.43,
    flameWidthFactor: 0.27,
    flameBlueBase: true,
    flameCrackle: false,
    flameSway: 0.42,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.thickPillarRuns,
      count: 4,
      startProgress: 0.05,
      maxLength: 0.23,
      width: 0.09,
      gravityExponent: 1.32,
      hardening: 0.55,
      seed: 23,
    ),
    waxTexture: CandleWaxTexture.coolPillar,
    waxTextureStrength: 0.5,
    waxTop: Color(0xFFCFE4EC),
    waxMid: Color(0xFFA9CDD9),
    waxShadow: Color(0xFF7399A7),
    waxHighlight: Color(0xFFEEF8FB),
    drip: Color(0xFFB9D6E0),
    pool: Color(0xFF93BAC8),
    wick: Color(0xFF26333A),
    wickCharred: Color(0xFF0D1316),
    flameCore: Color(0xFFEAF8FF),
    flameMid: Color(0xFF9FD8F0),
    flameOuter: Color(0xFF5FA8D8),
    flameHalo: Color(0xFFB9E8FF),
    flameBlue: Color(0xFF4C9EE8),
    glow: Color(0xFFA6DDF2),
    backgroundGlow: Color(0xFF5B9CC0),
    tableShadow: Color(0xFF0A1218),
    holderPalette: CandleHolderPalette(
      light: Color(0xFF6B737B),
      mid: Color(0xFF444B53),
      dark: Color(0xFF24292F),
      highlight: Color(0xFF99A3AC),
      edge: Color(0xFF12161A),
      secondaryLight: Color(0xFFD8D3C8),
      secondaryMid: Color(0xFFA7A398),
      secondaryDark: Color(0xFF6F6D66),
      secondaryHighlight: Color(0xFFFFF7EA),
    ),
  );

  static const CandleTheme forest = CandleTheme(
    style: CandleThemeStyle.forest,
    label: 'Forest',
    description:
        'Green soy candle in an amber jar with its wooden lid beside it.',
    shape: CandleShape.soyJar,
    holder: CandleHolderStyle.amberJarWithLid,
    flameStyle: CandleFlameStyle.cracklingWide,
    flameHeightFactor: 0.50,
    flameWidthFactor: 0.34,
    flameBlueBase: false,
    flameCrackle: true,
    flameSway: 0.65,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.lightSoyBeads,
      count: 3,
      startProgress: 0.12,
      maxLength: 0.18,
      width: 0.10,
      gravityExponent: 1.15,
      hardening: 0.80,
      seed: 37,
    ),
    waxTexture: CandleWaxTexture.soySpeckled,
    waxTextureStrength: 0.7,
    waxTop: Color(0xFFD9E5CC),
    waxMid: Color(0xFFA8BE97),
    waxShadow: Color(0xFF6F8A60),
    waxHighlight: Color(0xFFEEF6E5),
    drip: Color(0xFFBCCFAE),
    pool: Color(0xFF9CB68B),
    wick: Color(0xFF4A3826),
    wickCharred: Color(0xFF1A110A),
    flameCore: Color(0xFFFFF6DC),
    flameMid: Color(0xFFF4C96E),
    flameOuter: Color(0xFFE2853C),
    flameHalo: Color(0xFFFFD28A),
    flameBlue: Color(0xFF7FB0D8),
    glow: Color(0xFFF0C67A),
    backgroundGlow: Color(0xFF8FAF6A),
    tableShadow: Color(0xFF10160B),
    holderPalette: CandleHolderPalette(
      light: Color(0xFFD9A052),
      mid: Color(0xFFA9682A),
      dark: Color(0xFF6B3D16),
      highlight: Color(0xFFFFD899),
      edge: Color(0xFF3B210D),
      secondaryLight: Color(0xFFDDB888),
      secondaryMid: Color(0xFFB58A58),
      secondaryDark: Color(0xFF6F4A27),
      secondaryHighlight: Color(0xFFF5DDB3),
    ),
  );

  static const CandleTheme rose = CandleTheme(
    style: CandleThemeStyle.rose,
    label: 'Rose',
    description: 'Layered rose-shaped pink candle on a porcelain saucer.',
    shape: CandleShape.roseSculpted,
    holder: CandleHolderStyle.porcelainSaucer,
    flameStyle: CandleFlameStyle.softSmall,
    flameHeightFactor: 0.26,
    flameWidthFactor: 0.16,
    flameBlueBase: false,
    flameCrackle: false,
    flameSway: 0.32,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.petalGlaze,
      count: 3,
      startProgress: 0.10,
      maxLength: 0.22,
      width: 0.10,
      gravityExponent: 1.7,
      hardening: 0.75,
      seed: 41,
    ),
    waxTexture: CandleWaxTexture.layeredPetal,
    waxTextureStrength: 0.65,
    waxTop: Color(0xFFF5CEDB),
    waxMid: Color(0xFFE3A3B7),
    waxShadow: Color(0xFFA9617A),
    waxHighlight: Color(0xFFFFF0F5),
    drip: Color(0xFFF0B9C8),
    pool: Color(0xFFDC98AD),
    wick: Color(0xFF4A3036),
    wickCharred: Color(0xFF1A0F12),
    flameCore: Color(0xFFFFF8EA),
    flameMid: Color(0xFFFFD7A8),
    flameOuter: Color(0xFFF29A7A),
    flameHalo: Color(0xFFFFD1C2),
    flameBlue: Color(0xFF86B0DE),
    glow: Color(0xFFFFBFAE),
    backgroundGlow: Color(0xFFD99CA6),
    tableShadow: Color(0xFF24151A),
    holderPalette: CandleHolderPalette(
      light: Color(0xFFF7F4EF),
      mid: Color(0xFFDCD5CC),
      dark: Color(0xFFA69E95),
      highlight: Color(0xFFFFFFFF),
      edge: Color(0xFF6B625B),
      secondaryLight: Color(0xFFF8E7EA),
      secondaryMid: Color(0xFFE3BEC6),
      secondaryDark: Color(0xFF9C7C84),
      secondaryHighlight: Color(0xFFFFF6F8),
    ),
  );

  static const CandleTheme obsidian = CandleTheme(
    style: CandleThemeStyle.obsidian,
    label: 'Obsidian',
    description: 'Black hexagonal column with gold rim on a marble block.',
    shape: CandleShape.hexColumn,
    holder: CandleHolderStyle.marbleBlock,
    flameStyle: CandleFlameStyle.tallNarrow,
    flameHeightFactor: 0.82,
    flameWidthFactor: 0.145,
    flameBlueBase: false,
    flameCrackle: false,
    flameSway: 0.48,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.tarHexRuns,
      count: 2,
      startProgress: 0.08,
      maxLength: 0.28,
      width: 0.09,
      gravityExponent: 1.8,
      hardening: 0.85,
      seed: 53,
    ),
    waxTexture: CandleWaxTexture.matteHex,
    waxTextureStrength: 0.45,
    waxTop: Color(0xFF4A4C54),
    waxMid: Color(0xFF2A2C32),
    waxShadow: Color(0xFF121317),
    waxHighlight: Color(0xFF7A7E88),
    drip: Color(0xFF34363D),
    pool: Color(0xFF23242A),
    wick: Color(0xFF2A2A2C),
    wickCharred: Color(0xFF0A0A0C),
    flameCore: Color(0xFFFFF5D6),
    flameMid: Color(0xFFF8C66A),
    flameOuter: Color(0xFFE0943E),
    flameHalo: Color(0xFFFFD27F),
    flameBlue: Color(0xFF7BA8D8),
    glow: Color(0xFFF2C36A),
    backgroundGlow: Color(0xFFC8A36A),
    tableShadow: Color(0xFF07070A),
    holderPalette: CandleHolderPalette(
      light: Color(0xFFD7D2C8),
      mid: Color(0xFFABA49A),
      dark: Color(0xFF756E66),
      highlight: Color(0xFFF2EFE8),
      edge: Color(0xFF4E4842),
      secondaryLight: Color(0xFFFFF1C0),
      secondaryMid: Color(0xFFE6C36E),
      secondaryDark: Color(0xFF7B5B21),
      secondaryHighlight: Color(0xFFFFFAE3),
    ),
  );

  static const CandleTheme royal = CandleTheme(
    style: CandleThemeStyle.royal,
    label: 'Royal',
    description:
        'Three purple candles of different heights on a silver candelabrum.',
    shape: CandleShape.candleCluster,
    holder: CandleHolderStyle.silverCandelabrum,
    flameStyle: CandleFlameStyle.cluster,
    flameHeightFactor: 1.35,
    flameWidthFactor: 0.29,
    flameBlueBase: false,
    flameCrackle: false,
    flameSway: 0.60,
    dripBehavior: CandleDripBehavior(
      style: CandleDripStyle.longTaperRuns,
      count: 4,
      startProgress: 0.09,
      maxLength: 0.30,
      width: 0.14,
      gravityExponent: 1.5,
      hardening: 0.65,
      seed: 67,
    ),
    waxTexture: CandleWaxTexture.glossyPurple,
    waxTextureStrength: 0.58,
    waxTop: Color(0xFF8B5BB8),
    waxMid: Color(0xFF6B3C96),
    waxShadow: Color(0xFF47266B),
    waxHighlight: Color(0xFFC7A4E8),
    drip: Color(0xFF7B4BA8),
    pool: Color(0xFF5B3390),
    wick: Color(0xFF33203F),
    wickCharred: Color(0xFF100817),
    flameCore: Color(0xFFFFF6DE),
    flameMid: Color(0xFFF0C87A),
    flameOuter: Color(0xFFD88B48),
    flameHalo: Color(0xFFFFD79A),
    flameBlue: Color(0xFF7EA9DC),
    glow: Color(0xFFE8C27A),
    backgroundGlow: Color(0xFF8E72B8),
    tableShadow: Color(0xFF0D0A12),
    holderPalette: CandleHolderPalette(
      light: Color(0xFFE9EDF2),
      mid: Color(0xFFADB4BD),
      dark: Color(0xFF6B737D),
      highlight: Color(0xFFFFFFFF),
      edge: Color(0xFF3F464E),
      secondaryLight: Color(0xFFD5DBE2),
      secondaryMid: Color(0xFF9CA4AE),
      secondaryDark: Color(0xFF5F6771),
      secondaryHighlight: Color(0xFFF8FAFC),
    ),
  );

  static const List<CandleTheme> values = <CandleTheme>[
    classic,
    ocean,
    forest,
    rose,
    obsidian,
    royal,
  ];

  CandleTheme forSession(SessionType type) {
    if (type == SessionType.focus || type == SessionType.custom) return this;
    final isLong = type == SessionType.longBreak;
    return copyWithFlame(
      flameCore: isLong ? const Color(0xFFEAF6FF) : const Color(0xFFFFF2D8),
      flameMid: isLong ? const Color(0xFF9FD0E8) : const Color(0xFFF0C98A),
      flameOuter: isLong ? const Color(0xFF6FAFD0) : const Color(0xFFD89A62),
      flameHalo: isLong ? const Color(0xFFC5E6F7) : const Color(0xFFFFDDB8),
      glow: isLong ? const Color(0xFF9CC8E8) : const Color(0xFFE8C89A),
      backgroundGlow: isLong
          ? const Color(0xFF7FAEC8)
          : const Color(0xFFD0A878),
    );
  }

  CandleTheme copyWithFlame({
    required Color flameCore,
    required Color flameMid,
    required Color flameOuter,
    required Color flameHalo,
    required Color glow,
    required Color backgroundGlow,
  }) {
    return CandleTheme(
      style: style,
      label: label,
      description: description,
      shape: shape,
      holder: holder,
      flameStyle: flameStyle,
      flameHeightFactor: flameHeightFactor,
      flameWidthFactor: flameWidthFactor,
      flameBlueBase: flameBlueBase,
      flameCrackle: flameCrackle,
      flameSway: flameSway,
      dripBehavior: dripBehavior,
      waxTexture: waxTexture,
      waxTextureStrength: waxTextureStrength,
      waxTop: waxTop,
      waxMid: waxMid,
      waxShadow: waxShadow,
      waxHighlight: waxHighlight,
      drip: drip,
      pool: pool,
      wick: wick,
      wickCharred: wickCharred,
      flameCore: flameCore,
      flameMid: flameMid,
      flameOuter: flameOuter,
      flameHalo: flameHalo,
      flameBlue: flameBlue,
      glow: glow,
      backgroundGlow: backgroundGlow,
      tableShadow: tableShadow,
      holderPalette: holderPalette,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CandleTheme &&
            other.style == style &&
            other.label == label &&
            other.description == description &&
            other.shape == shape &&
            other.holder == holder &&
            other.flameStyle == flameStyle &&
            other.flameHeightFactor == flameHeightFactor &&
            other.flameWidthFactor == flameWidthFactor &&
            other.flameBlueBase == flameBlueBase &&
            other.flameCrackle == flameCrackle &&
            other.flameSway == flameSway &&
            other.dripBehavior == dripBehavior &&
            other.waxTexture == waxTexture &&
            other.waxTextureStrength == waxTextureStrength &&
            other.waxTop == waxTop &&
            other.waxMid == waxMid &&
            other.waxShadow == waxShadow &&
            other.waxHighlight == waxHighlight &&
            other.drip == drip &&
            other.pool == pool &&
            other.wick == wick &&
            other.wickCharred == wickCharred &&
            other.flameCore == flameCore &&
            other.flameMid == flameMid &&
            other.flameOuter == flameOuter &&
            other.flameHalo == flameHalo &&
            other.flameBlue == flameBlue &&
            other.glow == glow &&
            other.backgroundGlow == backgroundGlow &&
            other.tableShadow == tableShadow &&
            other.holderPalette == holderPalette;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    style,
    label,
    description,
    shape,
    holder,
    flameStyle,
    flameHeightFactor,
    flameWidthFactor,
    flameBlueBase,
    flameCrackle,
    flameSway,
    dripBehavior,
    waxTexture,
    waxTextureStrength,
    waxTop,
    waxMid,
    waxShadow,
    waxHighlight,
    drip,
    pool,
    wick,
    wickCharred,
    flameCore,
    flameMid,
    flameOuter,
    flameHalo,
    flameBlue,
    glow,
    backgroundGlow,
    tableShadow,
    holderPalette,
  ]);
}
