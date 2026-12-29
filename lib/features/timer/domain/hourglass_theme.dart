import 'package:flutter/painting.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/hourglass_geometry.dart';

/// Structural frame family of an hourglass theme.
enum HourglassFrameDesign {
  turnedWalnut,
  slimRods,
  bambooRope,
  roseGoldArms,
  angularObsidian,
  brassMarble,
}

enum HourglassMaterialKind {
  wood,
  brushedSilver,
  bamboo,
  polishedRoseGold,
  matteObsidian,
  brass,
  marble,
  glass,
}

enum HourglassSandTexture {
  fineGolden,
  beachShell,
  coarseGrain,
  fineShimmer,
  volcanicGlint,
  royalPurple,
}

/// Material palette for frame, secondary trim and glass.
class HourglassMaterials {
  const HourglassMaterials({
    required this.frameLight,
    required this.frameMid,
    required this.frameDark,
    required this.frameHighlight,
    required this.frameEdge,
    required this.frameShadow,
    required this.secondaryLight,
    required this.secondaryMid,
    required this.secondaryDark,
    required this.secondaryVein,
    required this.glassTint,
    required this.glassAlpha,
    required this.glassEdgeLight,
    required this.glassEdgeDark,
    required this.reflection,
    required this.reflectionStrength,
  });

  final Color frameLight;
  final Color frameMid;
  final Color frameDark;
  final Color frameHighlight;
  final Color frameEdge;
  final Color frameShadow;
  final Color secondaryLight;
  final Color secondaryMid;
  final Color secondaryDark;
  final Color secondaryVein;
  final Color glassTint;
  final double glassAlpha;
  final Color glassEdgeLight;
  final Color glassEdgeDark;
  final Color reflection;
  final double reflectionStrength;

  HourglassMaterials copyWith({
    Color? frameLight,
    Color? frameMid,
    Color? frameDark,
    Color? frameHighlight,
    Color? frameEdge,
    Color? frameShadow,
    Color? secondaryLight,
    Color? secondaryMid,
    Color? secondaryDark,
    Color? secondaryVein,
  }) {
    return HourglassMaterials(
      frameLight: frameLight ?? this.frameLight,
      frameMid: frameMid ?? this.frameMid,
      frameDark: frameDark ?? this.frameDark,
      frameHighlight: frameHighlight ?? this.frameHighlight,
      frameEdge: frameEdge ?? this.frameEdge,
      frameShadow: frameShadow ?? this.frameShadow,
      secondaryLight: secondaryLight ?? this.secondaryLight,
      secondaryMid: secondaryMid ?? this.secondaryMid,
      secondaryDark: secondaryDark ?? this.secondaryDark,
      secondaryVein: secondaryVein ?? this.secondaryVein,
      glassTint: glassTint,
      glassAlpha: glassAlpha,
      glassEdgeLight: glassEdgeLight,
      glassEdgeDark: glassEdgeDark,
      reflection: reflection,
      reflectionStrength: reflectionStrength,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HourglassMaterials &&
            other.frameLight == frameLight &&
            other.frameMid == frameMid &&
            other.frameDark == frameDark &&
            other.frameHighlight == frameHighlight &&
            other.frameEdge == frameEdge &&
            other.frameShadow == frameShadow &&
            other.secondaryLight == secondaryLight &&
            other.secondaryMid == secondaryMid &&
            other.secondaryDark == secondaryDark &&
            other.secondaryVein == secondaryVein &&
            other.glassTint == glassTint &&
            other.glassAlpha == glassAlpha &&
            other.glassEdgeLight == glassEdgeLight &&
            other.glassEdgeDark == glassEdgeDark &&
            other.reflection == reflection &&
            other.reflectionStrength == reflectionStrength;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    frameLight,
    frameMid,
    frameDark,
    frameHighlight,
    frameEdge,
    frameShadow,
    secondaryLight,
    secondaryMid,
    secondaryDark,
    secondaryVein,
    glassTint,
    glassAlpha,
    glassEdgeLight,
    glassEdgeDark,
    reflection,
    reflectionStrength,
  ]);
}

/// Complete visual configuration for one hourglass design.
///
/// The model owns the frame style, material palette, glass silhouette path
/// parameters, neck width, glass tint, sand palette, grain size and sand
/// texture. Everything the painter and physics simulation need comes from here.
class HourglassTheme {
  const HourglassTheme({
    required this.style,
    required this.label,
    required this.description,
    required this.frameStyle,
    required this.primaryMaterial,
    required this.secondaryMaterial,
    required this.materials,
    required this.glassShape,
    required this.glassTop,
    required this.glassBottom,
    required this.bulbWidth,
    required this.neckWidth,
    required this.neckLength,
    required this.sand,
    required this.sandDark,
    required this.sandHighlight,
    required this.sandShadow,
    required this.sandFleck,
    required this.sandGlint,
    required this.grainSize,
    required this.grainDensity,
    required this.sandTexture,
    required this.reposeAngle,
    required this.accent,
    required this.shadowColor,
  });

  final HourglassThemeStyle style;
  final String label;
  final String description;

  /// Frame style used to choose the structural silhouette renderer.
  final HourglassFrameDesign frameStyle;
  final HourglassMaterialKind primaryMaterial;
  final HourglassMaterialKind secondaryMaterial;
  final HourglassMaterials materials;

  // Glass vessel description.
  final HourglassGlassShape glassShape;
  final double glassTop;
  final double glassBottom;
  final double bulbWidth;
  final double neckWidth;
  final double neckLength;

  Color get glassTint => materials.glassTint;
  double get glassAlpha => materials.glassAlpha;
  Color get glassEdgeLight => materials.glassEdgeLight;
  Color get glassEdgeDark => materials.glassEdgeDark;

  // Sand description.
  final Color sand;
  final Color sandDark;
  final Color sandHighlight;
  final Color sandShadow;
  final Color sandFleck;
  final Color sandGlint;
  final double grainSize;
  final double grainDensity;
  final HourglassSandTexture sandTexture;
  final double reposeAngle;

  final Color accent;
  final Color shadowColor;

  HourglassGeometry geometryFor(double size) {
    return HourglassGeometry.resolve(
      size: size,
      glassShape: glassShape,
      glassTop: glassTop,
      glassBottom: glassBottom,
      bulbWidth: bulbWidth,
      neckWidth: neckWidth,
      neckLength: neckLength,
      reposeAngle: reposeAngle,
    );
  }

  /// The theme's exact glass outline for a resolved geometry.
  Path glassPath(HourglassGeometry geometry) => geometry.glassPath;

  /// Sand colour choices exposed by the user override setting.
  static HourglassTheme forStyle(HourglassThemeStyle style) {
    switch (style) {
      case HourglassThemeStyle.classicAmber:
        return classicAmber;
      case HourglassThemeStyle.ocean:
        return ocean;
      case HourglassThemeStyle.forest:
        return forest;
      case HourglassThemeStyle.rose:
        return rose;
      case HourglassThemeStyle.obsidian:
        return obsidian;
      case HourglassThemeStyle.royal:
        return royal;
    }
  }

  static const HourglassTheme classicAmber = HourglassTheme(
    style: HourglassThemeStyle.classicAmber,
    label: 'Classic Amber',
    description: 'Turned walnut, clear rounded glass and fine golden sand.',
    frameStyle: HourglassFrameDesign.turnedWalnut,
    primaryMaterial: HourglassMaterialKind.wood,
    secondaryMaterial: HourglassMaterialKind.wood,
    materials: HourglassMaterials(
      frameLight: Color(0xFFB98A5E),
      frameMid: Color(0xFF7A5334),
      frameDark: Color(0xFF4A2F1B),
      frameHighlight: Color(0xFFE0B98A),
      frameEdge: Color(0xFF2E1C10),
      frameShadow: Color(0xFF1A100A),
      secondaryLight: Color(0xFFD8B07A),
      secondaryMid: Color(0xFF9B6C3F),
      secondaryDark: Color(0xFF5A3A20),
      secondaryVein: Color(0xFF6B4A2E),
      glassTint: Color(0xFFFFFFFF),
      glassAlpha: 0.09,
      glassEdgeLight: Color(0xFFFFFFFF),
      glassEdgeDark: Color(0xFFB0A487),
      reflection: Color(0xFFFFF7EA),
      reflectionStrength: 0.55,
    ),
    glassShape: HourglassGlassShape.classicRounded,
    glassTop: 0.13,
    glassBottom: 0.87,
    bulbWidth: 0.31,
    neckWidth: 0.045,
    neckLength: 0.02,
    sand: Color(0xFFE3B768),
    sandDark: Color(0xFFC49345),
    sandHighlight: Color(0xFFFFE6AC),
    sandShadow: Color(0xFF8B5E27),
    sandFleck: Color(0xFF6D4520),
    sandGlint: Color(0xFFFFF3CE),
    grainSize: 1.05,
    grainDensity: 1.0,
    sandTexture: HourglassSandTexture.fineGolden,
    reposeAngle: 33,
    accent: Color(0xFFE6A756),
    shadowColor: Color(0xFF120C08),
  );

  static const HourglassTheme ocean = HourglassTheme(
    style: HourglassThemeStyle.ocean,
    label: 'Ocean',
    description:
        'Brushed silver rods, pale blue teardrop glass and shell sand.',
    frameStyle: HourglassFrameDesign.slimRods,
    primaryMaterial: HourglassMaterialKind.brushedSilver,
    secondaryMaterial: HourglassMaterialKind.glass,
    materials: HourglassMaterials(
      frameLight: Color(0xFFE8ECF0),
      frameMid: Color(0xFFA8AFB8),
      frameDark: Color(0xFF6E7680),
      frameHighlight: Color(0xFFFFFFFF),
      frameEdge: Color(0xFF4D545C),
      frameShadow: Color(0xFF1B2026),
      secondaryLight: Color(0xFFCDD5DC),
      secondaryMid: Color(0xFF8D96A0),
      secondaryDark: Color(0xFF56606A),
      secondaryVein: Color(0xFFB7C1CA),
      glassTint: Color(0xFFCDEBFA),
      glassAlpha: 0.20,
      glassEdgeLight: Color(0xFFF7FCFF),
      glassEdgeDark: Color(0xFF6FA6C2),
      reflection: Color(0xFFFFFFFF),
      reflectionStrength: 0.72,
    ),
    glassShape: HourglassGlassShape.oceanTeardrop,
    glassTop: 0.085,
    glassBottom: 0.915,
    bulbWidth: 0.255,
    neckWidth: 0.028,
    neckLength: 0.04,
    sand: Color(0xFFF4F1E8),
    sandDark: Color(0xFFDAD3C4),
    sandHighlight: Color(0xFFFFFFFF),
    sandShadow: Color(0xFFB8AF9E),
    sandFleck: Color(0xFFF1D1C6),
    sandGlint: Color(0xFFFFFFFF),
    grainSize: 0.95,
    grainDensity: 1.1,
    sandTexture: HourglassSandTexture.beachShell,
    reposeAngle: 31,
    accent: Color(0xFF8FD3EE),
    shadowColor: Color(0xFF0A1620),
  );

  static const HourglassTheme forest = HourglassTheme(
    style: HourglassThemeStyle.forest,
    label: 'Forest',
    description: 'Rope-bound bamboo, short wide bulbs and coarse moss sand.',
    frameStyle: HourglassFrameDesign.bambooRope,
    primaryMaterial: HourglassMaterialKind.bamboo,
    secondaryMaterial: HourglassMaterialKind.wood,
    materials: HourglassMaterials(
      frameLight: Color(0xFFC9BA7D),
      frameMid: Color(0xFF9A8C55),
      frameDark: Color(0xFF625934),
      frameHighlight: Color(0xFFEAE0AE),
      frameEdge: Color(0xFF3B3420),
      frameShadow: Color(0xFF14180E),
      secondaryLight: Color(0xFFD4B77C),
      secondaryMid: Color(0xFFB39358),
      secondaryDark: Color(0xFF7D6236),
      secondaryVein: Color(0xFF6E5730),
      glassTint: Color(0xFFDDF0D9),
      glassAlpha: 0.14,
      glassEdgeLight: Color(0xFFF2FAF0),
      glassEdgeDark: Color(0xFF7F9F7C),
      reflection: Color(0xFFF8FFF5),
      reflectionStrength: 0.42,
    ),
    glassShape: HourglassGlassShape.forestWide,
    glassTop: 0.18,
    glassBottom: 0.82,
    bulbWidth: 0.35,
    neckWidth: 0.06,
    neckLength: 0.03,
    sand: Color(0xFF6F8B4F),
    sandDark: Color(0xFF4B6233),
    sandHighlight: Color(0xFFA9BF7B),
    sandShadow: Color(0xFF2F4222),
    sandFleck: Color(0xFF8B7A48),
    sandGlint: Color(0xFFC9D6A0),
    grainSize: 1.85,
    grainDensity: 0.62,
    sandTexture: HourglassSandTexture.coarseGrain,
    reposeAngle: 38,
    accent: Color(0xFF9DB87A),
    shadowColor: Color(0xFF0B120A),
  );

  static const HourglassTheme rose = HourglassTheme(
    style: HourglassThemeStyle.rose,
    label: 'Rose',
    description: 'Curved rose gold arms, blush glass and shimmering pink sand.',
    frameStyle: HourglassFrameDesign.roseGoldArms,
    primaryMaterial: HourglassMaterialKind.polishedRoseGold,
    secondaryMaterial: HourglassMaterialKind.glass,
    materials: HourglassMaterials(
      frameLight: Color(0xFFF7C8BE),
      frameMid: Color(0xFFC98279),
      frameDark: Color(0xFF7C4645),
      frameHighlight: Color(0xFFFFF2EC),
      frameEdge: Color(0xFF4E2A2C),
      frameShadow: Color(0xFF241012),
      secondaryLight: Color(0xFFF9D7D0),
      secondaryMid: Color(0xFFD5988F),
      secondaryDark: Color(0xFF92605C),
      secondaryVein: Color(0xFFE8B7AF),
      glassTint: Color(0xFFFFE3EC),
      glassAlpha: 0.18,
      glassEdgeLight: Color(0xFFFFFFFF),
      glassEdgeDark: Color(0xFFC98A9B),
      reflection: Color(0xFFFFF9FB),
      reflectionStrength: 0.80,
    ),
    glassShape: HourglassGlassShape.roseCurvy,
    glassTop: 0.13,
    glassBottom: 0.87,
    bulbWidth: 0.30,
    neckWidth: 0.022,
    neckLength: 0.17,
    sand: Color(0xFFE5A6B4),
    sandDark: Color(0xFFC77E90),
    sandHighlight: Color(0xFFFFD9E2),
    sandShadow: Color(0xFF9B5A6A),
    sandFleck: Color(0xFFFFE8EE),
    sandGlint: Color(0xFFFFFFFF),
    grainSize: 0.72,
    grainDensity: 1.28,
    sandTexture: HourglassSandTexture.fineShimmer,
    reposeAngle: 32,
    accent: Color(0xFFF3AFC0),
    shadowColor: Color(0xFF271219),
  );

  static const HourglassTheme obsidian = HourglassTheme(
    style: HourglassThemeStyle.obsidian,
    label: 'Obsidian',
    description: 'Gold-edged black metal, straight smoky bulbs and dark sand.',
    frameStyle: HourglassFrameDesign.angularObsidian,
    primaryMaterial: HourglassMaterialKind.matteObsidian,
    secondaryMaterial: HourglassMaterialKind.brass,
    materials: HourglassMaterials(
      frameLight: Color(0xFF34363E),
      frameMid: Color(0xFF1A1B20),
      frameDark: Color(0xFF08090C),
      frameHighlight: Color(0xFF5B5E69),
      frameEdge: Color(0xFFD4AF57),
      frameShadow: Color(0xFF000000),
      secondaryLight: Color(0xFFE8CB7C),
      secondaryMid: Color(0xFFB58B38),
      secondaryDark: Color(0xFF6E501A),
      secondaryVein: Color(0xFF2A2C32),
      glassTint: Color(0xFF3A3B42),
      glassAlpha: 0.34,
      glassEdgeLight: Color(0xFFC9C6BA),
      glassEdgeDark: Color(0xFF55555E),
      reflection: Color(0xFFD9D5C8),
      reflectionStrength: 0.36,
    ),
    glassShape: HourglassGlassShape.obsidianConical,
    glassTop: 0.13,
    glassBottom: 0.87,
    bulbWidth: 0.335,
    neckWidth: 0.036,
    neckLength: 0.004,
    sand: Color(0xFF4E4E56),
    sandDark: Color(0xFF2E2E34),
    sandHighlight: Color(0xFF94949E),
    sandShadow: Color(0xFF16161A),
    sandFleck: Color(0xFF6A6A74),
    sandGlint: Color(0xFFE8C87A),
    grainSize: 1.3,
    grainDensity: 0.9,
    sandTexture: HourglassSandTexture.volcanicGlint,
    reposeAngle: 35,
    accent: Color(0xFFD4AF57),
    shadowColor: Color(0xFF000000),
  );

  static const HourglassTheme royal = HourglassTheme(
    style: HourglassThemeStyle.royal,
    label: 'Royal',
    description: 'Carved brass columns, stepped marble bases and purple sand.',
    frameStyle: HourglassFrameDesign.brassMarble,
    primaryMaterial: HourglassMaterialKind.brass,
    secondaryMaterial: HourglassMaterialKind.marble,
    materials: HourglassMaterials(
      frameLight: Color(0xFFF2D48A),
      frameMid: Color(0xFFC29A4B),
      frameDark: Color(0xFF755321),
      frameHighlight: Color(0xFFFFF1C4),
      frameEdge: Color(0xFF4B3311),
      frameShadow: Color(0xFF1C150A),
      secondaryLight: Color(0xFFF5F1E9),
      secondaryMid: Color(0xFFD6CFC2),
      secondaryDark: Color(0xFF9E9688),
      secondaryVein: Color(0xFFB5AC9A),
      glassTint: Color(0xFFEAF6FF),
      glassAlpha: 0.10,
      glassEdgeLight: Color(0xFFFFFFFF),
      glassEdgeDark: Color(0xFF9FB4C6),
      reflection: Color(0xFFFFFFFF),
      reflectionStrength: 0.92,
    ),
    glassShape: HourglassGlassShape.royalPear,
    glassTop: 0.135,
    glassBottom: 0.865,
    bulbWidth: 0.36,
    neckWidth: 0.055,
    neckLength: 0.04,
    sand: Color(0xFF7B4EB5),
    sandDark: Color(0xFF5A3390),
    sandHighlight: Color(0xFFC8A5EE),
    sandShadow: Color(0xFF3B2160),
    sandFleck: Color(0xFFA783D8),
    sandGlint: Color(0xFFF3E6FF),
    grainSize: 1.1,
    grainDensity: 1.0,
    sandTexture: HourglassSandTexture.royalPurple,
    reposeAngle: 30,
    accent: Color(0xFFB58AE0),
    shadowColor: Color(0xFF120C1C),
  );

  static const List<HourglassTheme> values = <HourglassTheme>[
    classicAmber,
    ocean,
    forest,
    rose,
    obsidian,
    royal,
  ];

  /// Applies optional user finish/sand overrides while keeping the silhouette
  /// and grain physics of the selected theme.
  HourglassTheme withOverrides({
    HourglassSandColor sandColor = HourglassSandColor.matchTheme,
    HourglassFrameStyle frameStyle = HourglassFrameStyle.matchTheme,
    Color? accentColor,
  }) {
    var result = this;

    switch (sandColor) {
      case HourglassSandColor.matchTheme:
        break;
      case HourglassSandColor.golden:
        result = result.copyWith(
          sand: const Color(0xFFE3B768),
          sandDark: const Color(0xFFC49345),
          sandHighlight: const Color(0xFFFFE6AC),
          sandShadow: const Color(0xFF8B5E27),
          sandFleck: const Color(0xFF6D4520),
          sandGlint: const Color(0xFFFFF3CE),
          grainSize: 1.05,
          grainDensity: 1.0,
          sandTexture: HourglassSandTexture.fineGolden,
        );
        break;
      case HourglassSandColor.white:
        result = result.copyWith(
          sand: const Color(0xFFF4F1E8),
          sandDark: const Color(0xFFDAD3C4),
          sandHighlight: const Color(0xFFFFFFFF),
          sandShadow: const Color(0xFFB8AF9E),
          sandFleck: const Color(0xFFF1D1C6),
          sandGlint: const Color(0xFFFFFFFF),
          grainSize: 0.95,
          grainDensity: 1.1,
          sandTexture: HourglassSandTexture.beachShell,
        );
        break;
      case HourglassSandColor.redDesert:
        result = result.copyWith(
          sand: const Color(0xFFD07A5A),
          sandDark: const Color(0xFFB85A3E),
          sandHighlight: const Color(0xFFF2B39A),
          sandShadow: const Color(0xFF7A3A28),
          sandFleck: const Color(0xFF8E4A32),
          sandGlint: const Color(0xFFFFD9C8),
          grainSize: 1.5,
          grainDensity: 0.78,
          sandTexture: HourglassSandTexture.coarseGrain,
        );
        break;
      case HourglassSandColor.blackVolcanic:
        result = result.copyWith(
          sand: const Color(0xFF4E4E56),
          sandDark: const Color(0xFF2E2E34),
          sandHighlight: const Color(0xFF94949E),
          sandShadow: const Color(0xFF16161A),
          sandFleck: const Color(0xFF6A6A74),
          sandGlint: const Color(0xFFE8C87A),
          grainSize: 1.3,
          grainDensity: 0.9,
          sandTexture: HourglassSandTexture.volcanicGlint,
        );
        break;
    }

    switch (frameStyle) {
      case HourglassFrameStyle.matchTheme:
        break;
      case HourglassFrameStyle.wood:
        result = result.copyWith(
          primaryMaterial: HourglassMaterialKind.wood,
          secondaryMaterial: HourglassMaterialKind.wood,
          materials: result.materials.copyWith(
            frameLight: const Color(0xFFB98A5E),
            frameMid: const Color(0xFF7A5334),
            frameDark: const Color(0xFF4A2F1B),
            frameHighlight: const Color(0xFFE0B98A),
            frameEdge: const Color(0xFF2E1C10),
            frameShadow: const Color(0xFF1A100A),
            secondaryLight: const Color(0xFFD8B07A),
            secondaryMid: const Color(0xFF9B6C3F),
            secondaryDark: const Color(0xFF5A3A20),
            secondaryVein: const Color(0xFF6B4A2E),
          ),
        );
        break;
      case HourglassFrameStyle.metal:
        result = result.copyWith(
          primaryMaterial: HourglassMaterialKind.brushedSilver,
          secondaryMaterial: HourglassMaterialKind.brushedSilver,
          materials: result.materials.copyWith(
            frameLight: const Color(0xFFE8ECF0),
            frameMid: const Color(0xFFA8AFB8),
            frameDark: const Color(0xFF6E7680),
            frameHighlight: const Color(0xFFFFFFFF),
            frameEdge: const Color(0xFF4D545C),
            frameShadow: const Color(0xFF1B2026),
            secondaryLight: const Color(0xFFCDD5DC),
            secondaryMid: const Color(0xFF8D96A0),
            secondaryDark: const Color(0xFF56606A),
            secondaryVein: const Color(0xFFB7C1CA),
          ),
        );
        break;
      case HourglassFrameStyle.minimal:
        result = result.copyWith(
          primaryMaterial: HourglassMaterialKind.matteObsidian,
          secondaryMaterial: HourglassMaterialKind.marble,
          materials: result.materials.copyWith(
            frameLight: const Color(0xFF4A4E55),
            frameMid: const Color(0xFF2A2D33),
            frameDark: const Color(0xFF111317),
            frameHighlight: const Color(0xFF6E747D),
            frameEdge: const Color(0xFFA7ADB5),
            frameShadow: const Color(0xFF000000),
            secondaryLight: const Color(0xFFE8E6E1),
            secondaryMid: const Color(0xFFC2BEB6),
            secondaryDark: const Color(0xFF8A8680),
            secondaryVein: const Color(0xFF9E9A92),
          ),
        );
        break;
    }

    if (accentColor != null) {
      result = result.copyWith(accent: accentColor);
    }
    return result;
  }

  HourglassTheme copyWith({
    Color? sand,
    Color? sandDark,
    Color? sandHighlight,
    Color? sandShadow,
    Color? sandFleck,
    Color? sandGlint,
    double? grainSize,
    double? grainDensity,
    HourglassSandTexture? sandTexture,
    HourglassMaterialKind? primaryMaterial,
    HourglassMaterialKind? secondaryMaterial,
    HourglassMaterials? materials,
    Color? accent,
  }) {
    return HourglassTheme(
      style: style,
      label: label,
      description: description,
      frameStyle: frameStyle,
      primaryMaterial: primaryMaterial ?? this.primaryMaterial,
      secondaryMaterial: secondaryMaterial ?? this.secondaryMaterial,
      materials: materials ?? this.materials,
      glassShape: glassShape,
      glassTop: glassTop,
      glassBottom: glassBottom,
      bulbWidth: bulbWidth,
      neckWidth: neckWidth,
      neckLength: neckLength,
      sand: sand ?? this.sand,
      sandDark: sandDark ?? this.sandDark,
      sandHighlight: sandHighlight ?? this.sandHighlight,
      sandShadow: sandShadow ?? this.sandShadow,
      sandFleck: sandFleck ?? this.sandFleck,
      sandGlint: sandGlint ?? this.sandGlint,
      grainSize: grainSize ?? this.grainSize,
      grainDensity: grainDensity ?? this.grainDensity,
      sandTexture: sandTexture ?? this.sandTexture,
      reposeAngle: reposeAngle,
      accent: accent ?? this.accent,
      shadowColor: shadowColor,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HourglassTheme &&
            other.style == style &&
            other.label == label &&
            other.description == description &&
            other.frameStyle == frameStyle &&
            other.primaryMaterial == primaryMaterial &&
            other.secondaryMaterial == secondaryMaterial &&
            other.materials == materials &&
            other.glassShape == glassShape &&
            other.glassTop == glassTop &&
            other.glassBottom == glassBottom &&
            other.bulbWidth == bulbWidth &&
            other.neckWidth == neckWidth &&
            other.neckLength == neckLength &&
            other.sand == sand &&
            other.sandDark == sandDark &&
            other.sandHighlight == sandHighlight &&
            other.sandShadow == sandShadow &&
            other.sandFleck == sandFleck &&
            other.sandGlint == sandGlint &&
            other.grainSize == grainSize &&
            other.grainDensity == grainDensity &&
            other.sandTexture == sandTexture &&
            other.reposeAngle == reposeAngle &&
            other.accent == accent &&
            other.shadowColor == shadowColor;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    style,
    label,
    description,
    frameStyle,
    primaryMaterial,
    secondaryMaterial,
    materials,
    glassShape,
    glassTop,
    glassBottom,
    bulbWidth,
    neckWidth,
    neckLength,
    sand,
    sandDark,
    sandHighlight,
    sandShadow,
    sandFleck,
    sandGlint,
    grainSize,
    grainDensity,
    sandTexture,
    reposeAngle,
    accent,
    shadowColor,
  ]);
}
