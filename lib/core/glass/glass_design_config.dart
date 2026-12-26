import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Motion timing controlled centrally by [GlassDesignConfig].
class GlassMotionDesign {
  const GlassMotionDesign({
    this.fast = const Duration(milliseconds: 140),
    this.normal = const Duration(milliseconds: 260),
    this.slow = const Duration(milliseconds: 380),
    this.tabSwitch = const Duration(milliseconds: 240),
  });

  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Duration tabSwitch;
}

/// Material properties for one brightness variant.
class GlassMaterialDesign {
  const GlassMaterialDesign({
    required this.thickness,
    required this.blur,
    required this.frost,
    required this.frostOpacity,
    required this.refractiveIndex,
    required this.chromaticAberration,
    required this.saturation,
    required this.lightIntensity,
    required this.ambientStrength,
    required this.fresnelStrength,
    required this.rimShade,
    required this.rimLight,
    required this.bodyShade,
  });

  final double thickness;
  final double blur;
  final double frost;
  final double frostOpacity;
  final double refractiveIndex;
  final double chromaticAberration;
  final double saturation;
  final double lightIntensity;
  final double ambientStrength;
  final double fresnelStrength;
  final double rimShade;
  final double rimLight;
  final double bodyShade;

  /// iOS 27 calibrated light material, with frostWeight 2.0 for bright text.
  static const ios27Light = GlassMaterialDesign(
    thickness: 32,
    blur: 0.6,
    frost: 8,
    frostOpacity: 0.5,
    refractiveIndex: 1.24,
    chromaticAberration: 0,
    saturation: 2.1,
    lightIntensity: 0,
    ambientStrength: 0,
    fresnelStrength: 0,
    rimShade: 1,
    rimLight: 1,
    bodyShade: 0,
  );

  /// iOS 27 calibrated dark material; 1.32.1's single frost pass.
  static const ios27Dark = GlassMaterialDesign(
    thickness: 32,
    blur: 0.6,
    frost: 8,
    frostOpacity: 0.5,
    refractiveIndex: 1.24,
    chromaticAberration: 0,
    saturation: 1.4,
    lightIntensity: 0,
    ambientStrength: 0,
    fresnelStrength: 0,
    rimShade: 1,
    rimLight: 1.15,
    bodyShade: 0.28,
  );

  GlassThemeSettings applyTo(GlassThemeSettings base) {
    return base.copyWith(
      thickness: thickness,
      blur: blur,
      frost: frost,
      frostOpacity: frostOpacity,
      refractiveIndex: refractiveIndex,
      chromaticAberration: chromaticAberration,
      saturation: saturation,
      lightIntensity: lightIntensity,
      ambientStrength: ambientStrength,
      fresnelStrength: fresnelStrength,
      rimShade: rimShade,
      rimLight: rimLight,
      bodyShade: bodyShade,
    );
  }
}

/// Central visual/material/lighting/animation configuration.
///
/// Screens and widgets should not hard-code optics or timings. Change the
/// values here (or pass a derived config) to retune the whole application.
@immutable
class GlassDesignConfig {
  const GlassDesignConfig({
    this.style = GlassStyle.ios27,
    this.lightMaterial = GlassMaterialDesign.ios27Light,
    this.darkMaterial = GlassMaterialDesign.ios27Dark,
    this.stretch = 0.42,
    this.interactionScale = 1.14,
    this.resistance = 0.018,
    this.anchorStretch = true,
    this.motion = const GlassMotionDesign(),
    this.glowBlurRadius = 4.0,
    this.glowSpreadRadius = 0.0,
    this.glowOpacity = 1.0,
    this.backgroundGlowOpacity = 1.0,
    this.tabBarHeight = 54,
    this.tabBarHorizontalPadding = 21,
    this.tabBarVerticalPadding = 4,
    this.tabBarIndicatorOpacity = 0.16,
    this.tabBarSelectedFontSize = 10.5,
    this.tabBarUnselectedFontSize = 10.5,
    this.tabBarIconSize = 22,
  });

  final GlassStyle style;
  final GlassMaterialDesign lightMaterial;
  final GlassMaterialDesign darkMaterial;
  final double stretch;
  final double interactionScale;
  final double resistance;
  final bool anchorStretch;
  final GlassMotionDesign motion;
  final double glowBlurRadius;
  final double glowSpreadRadius;
  final double glowOpacity;
  final double backgroundGlowOpacity;
  final double tabBarHeight;
  final double tabBarHorizontalPadding;
  final double tabBarVerticalPadding;
  final double tabBarIndicatorOpacity;
  final double tabBarSelectedFontSize;
  final double tabBarUnselectedFontSize;
  final double tabBarIconSize;

  /// Default iOS 27 calibrated design used by the app.
  static const GlassDesignConfig ios27 = GlassDesignConfig();

  GlassDesignConfig copyWith({
    GlassStyle? style,
    GlassMaterialDesign? lightMaterial,
    GlassMaterialDesign? darkMaterial,
    double? stretch,
    double? interactionScale,
    double? resistance,
    bool? anchorStretch,
    GlassMotionDesign? motion,
    double? glowBlurRadius,
    double? glowSpreadRadius,
    double? glowOpacity,
    double? backgroundGlowOpacity,
    double? tabBarHeight,
    double? tabBarHorizontalPadding,
    double? tabBarVerticalPadding,
    double? tabBarIndicatorOpacity,
    double? tabBarSelectedFontSize,
    double? tabBarUnselectedFontSize,
    double? tabBarIconSize,
  }) {
    return GlassDesignConfig(
      style: style ?? this.style,
      lightMaterial: lightMaterial ?? this.lightMaterial,
      darkMaterial: darkMaterial ?? this.darkMaterial,
      stretch: stretch ?? this.stretch,
      interactionScale: interactionScale ?? this.interactionScale,
      resistance: resistance ?? this.resistance,
      anchorStretch: anchorStretch ?? this.anchorStretch,
      motion: motion ?? this.motion,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
      glowSpreadRadius: glowSpreadRadius ?? this.glowSpreadRadius,
      glowOpacity: glowOpacity ?? this.glowOpacity,
      backgroundGlowOpacity:
          backgroundGlowOpacity ?? this.backgroundGlowOpacity,
      tabBarHeight: tabBarHeight ?? this.tabBarHeight,
      tabBarHorizontalPadding:
          tabBarHorizontalPadding ?? this.tabBarHorizontalPadding,
      tabBarVerticalPadding:
          tabBarVerticalPadding ?? this.tabBarVerticalPadding,
      tabBarIndicatorOpacity:
          tabBarIndicatorOpacity ?? this.tabBarIndicatorOpacity,
      tabBarSelectedFontSize:
          tabBarSelectedFontSize ?? this.tabBarSelectedFontSize,
      tabBarUnselectedFontSize:
          tabBarUnselectedFontSize ?? this.tabBarUnselectedFontSize,
      tabBarIconSize: tabBarIconSize ?? this.tabBarIconSize,
    );
  }

  GlassThemeData toThemeData({bool reduceMotion = false}) {
    final GlassThemeVariant baseLight;
    final GlassThemeVariant baseDark;
    switch (style) {
      case GlassStyle.ios27:
        baseLight = GlassThemeVariant.ios27Light;
        baseDark = GlassThemeVariant.ios27Dark;
      case GlassStyle.ios26:
        baseLight = GlassThemeVariant.ios26Light;
        baseDark = GlassThemeVariant.ios26Dark;
      case GlassStyle.classic:
        baseLight = GlassThemeVariant.classicLight;
        baseDark = GlassThemeVariant.classicDark;
    }

    GlassGlowColors glowFor(GlassThemeVariant variant) {
      final base = variant.glowColors ?? GlassGlowColors.fallback;
      return base.copyWith(
        glowBlurRadius: glowBlurRadius,
        glowSpreadRadius: glowSpreadRadius,
        glowOpacity: glowOpacity,
      );
    }

    final light = baseLight.copyWith(
      settings: lightMaterial.applyTo(
        baseLight.settings ?? const GlassThemeSettings(),
      ),
      glowColors: glowFor(baseLight),
    );
    final dark = baseDark.copyWith(
      settings: darkMaterial.applyTo(
        baseDark.settings ?? const GlassThemeSettings(),
      ),
      glowColors: glowFor(baseDark),
    );

    return GlassThemeData(
      style: style,
      light: light,
      dark: dark,
      interaction: GlassInteractionSettings(
        stretch: reduceMotion ? 0.0 : stretch,
        interactionScale: reduceMotion ? 1.0 : interactionScale,
        resistance: reduceMotion ? 0.05 : resistance,
        anchorStretch: reduceMotion ? false : anchorStretch,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassDesignConfig &&
          style == other.style &&
          lightMaterial == other.lightMaterial &&
          darkMaterial == other.darkMaterial &&
          stretch == other.stretch &&
          interactionScale == other.interactionScale &&
          resistance == other.resistance &&
          anchorStretch == other.anchorStretch &&
          motion == other.motion &&
          glowBlurRadius == other.glowBlurRadius &&
          glowSpreadRadius == other.glowSpreadRadius &&
          glowOpacity == other.glowOpacity &&
          backgroundGlowOpacity == other.backgroundGlowOpacity &&
          tabBarHeight == other.tabBarHeight &&
          tabBarHorizontalPadding == other.tabBarHorizontalPadding &&
          tabBarVerticalPadding == other.tabBarVerticalPadding &&
          tabBarIndicatorOpacity == other.tabBarIndicatorOpacity &&
          tabBarSelectedFontSize == other.tabBarSelectedFontSize &&
          tabBarUnselectedFontSize == other.tabBarUnselectedFontSize &&
          tabBarIconSize == other.tabBarIconSize;

  @override
  int get hashCode => Object.hashAll([
    style,
    lightMaterial,
    darkMaterial,
    stretch,
    interactionScale,
    resistance,
    anchorStretch,
    motion,
    glowBlurRadius,
    glowSpreadRadius,
    glowOpacity,
    backgroundGlowOpacity,
    tabBarHeight,
    tabBarHorizontalPadding,
    tabBarVerticalPadding,
    tabBarIndicatorOpacity,
    tabBarSelectedFontSize,
    tabBarUnselectedFontSize,
    tabBarIconSize,
  ]);
}
