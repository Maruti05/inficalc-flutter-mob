import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../performance/device_capability.dart';
import 'glass_config.dart';

/// Central performance / rendering policy derived from the device profile and
/// the user's quality preference.
///
/// This controls:
/// - quality tiers and ceiling,
/// - adaptive warm-up/runtime thresholds and refresh-rate scaling,
/// - shader/GPU feature gates (premium lens warp, high-quality masking),
/// - per-surface quality separation for the floating tab bar,
/// - fallback behavior when shaders or GPU acceleration are unavailable.
@immutable
class GlassPerformanceConfig {
  const GlassPerformanceConfig({
    required this.tier,
    required this.adaptive,
    required this.minQuality,
    required this.maxQuality,
    required this.initialQuality,
    required this.targetFrameMs,
    required this.adaptToDisplayRefreshRate,
    required this.allowStepUp,
    required this.frostStep,
    required this.warmupPremiumThresholdMs,
    required this.warmupStandardThresholdMs,
    required this.minimalOpacity,
    required this.enablePremiumLensWarp,
    required this.enableHighQualityMasking,
    required this.enableDynamicLighting,
    required this.enableGlassShaders,
    required this.controlQuality,
    required this.tabBarIndicatorQuality,
    required this.tabBarBackgroundQuality,
    required this.ceiling,
    required this.reason,
  });

  final GlassPerformanceTier tier;
  final bool adaptive;
  final GlassQuality minQuality;
  final GlassQuality maxQuality;
  final GlassQuality? initialQuality;
  final int targetFrameMs;
  final bool adaptToDisplayRefreshRate;
  final bool allowStepUp;
  final bool frostStep;
  final double warmupPremiumThresholdMs;
  final double warmupStandardThresholdMs;
  final double minimalOpacity;
  final bool enablePremiumLensWarp;
  final bool enableHighQualityMasking;
  final bool enableDynamicLighting;
  final bool enableGlassShaders;

  /// Performance-first quality cap for buttons, chips, inputs, segmented
  /// controls and menus. Automatic mode uses the single-pass standard shader
  /// so hero glass surfaces stay responsive; an explicit Premium preference
  /// on capable hardware restores premium controls.
  final GlassQuality controlQuality;

  /// Quality used for the moving indicator of the floating tab bar. Never
  /// exceeds the adaptive effective tier at runtime.
  final GlassQuality tabBarIndicatorQuality;
  final GlassQuality tabBarBackgroundQuality;
  final GlassQuality ceiling;
  final String reason;

  /// Neutral defaults for isolated widget tests / fallback.
  static const defaults = GlassPerformanceConfig(
    tier: GlassPerformanceTier.balanced,
    adaptive: true,
    minQuality: GlassQuality.minimal,
    maxQuality: GlassQuality.premium,
    initialQuality: null,
    targetFrameMs: 16,
    adaptToDisplayRefreshRate: true,
    allowStepUp: true,
    frostStep: true,
    warmupPremiumThresholdMs: 20.0,
    warmupStandardThresholdMs: 28.0,
    minimalOpacity: 0.55,
    enablePremiumLensWarp: false,
    enableHighQualityMasking: false,
    enableDynamicLighting: false,
    enableGlassShaders: true,
    controlQuality: GlassQuality.standard,
    tabBarIndicatorQuality: GlassQuality.standard,
    tabBarBackgroundQuality: GlassQuality.standard,
    ceiling: GlassQuality.premium,
    reason: 'default',
  );

  /// Resolves the performance policy from hardware capability and preference.
  factory GlassPerformanceConfig.resolve(
    GlassQualityPreference preference, {
    DeviceCapability? capability,
    bool reduceMotion = false,
  }) {
    final cap = capability ?? DeviceCapability.current;
    final tier = cap.performanceTier;

    GlassQuality ceiling;
    String reason;
    if (!cap.supportsShaderFilters) {
      ceiling = GlassQuality.minimal;
      reason = 'shader filters unavailable';
    } else if (cap.isWeb ||
        cap.platform == TargetPlatform.windows ||
        cap.platform == TargetPlatform.linux) {
      ceiling = GlassQuality.standard;
      reason = 'platform capped to standard shader';
    } else if (cap.isPowerSaveMode) {
      ceiling = GlassQuality.minimal;
      reason = 'system power saver active';
    } else if (cap.isMemoryConstrained) {
      ceiling = GlassQuality.standard;
      reason = 'low RAM / low memory class';
    } else if (cap.isCpuConstrained) {
      ceiling = GlassQuality.standard;
      reason = 'CPU/memory profile constrained';
    } else {
      ceiling = GlassQuality.premium;
      reason = 'premium-capable device profile';
    }

    GlassQuality capTo(GlassQuality requested) {
      return requested.rank > ceiling.rank ? ceiling : requested;
    }

    final bool adaptive;
    final GlassQuality minQuality;
    final GlassQuality maxQuality;
    final GlassQuality? initialQuality;
    final bool allowStepUp;
    final bool frostStep;

    switch (preference) {
      case GlassQualityPreference.automatic:
        adaptive = true;
        minQuality = GlassQuality.minimal;
        maxQuality = ceiling;
        initialQuality = ceiling == GlassQuality.premium
            ? null
            : (ceiling == GlassQuality.standard
                  ? GlassQuality.standard
                  : GlassQuality.minimal);
        allowStepUp = ceiling == GlassQuality.premium;
        frostStep = ceiling == GlassQuality.premium;
      case GlassQualityPreference.premium:
        adaptive = false;
        minQuality = capTo(GlassQuality.premium);
        maxQuality = minQuality;
        initialQuality = minQuality;
        allowStepUp = false;
        frostStep = false;
      case GlassQualityPreference.standard:
        adaptive = false;
        minQuality = capTo(GlassQuality.standard);
        maxQuality = minQuality;
        initialQuality = minQuality;
        allowStepUp = false;
        frostStep = false;
      case GlassQualityPreference.minimal:
        adaptive = false;
        minQuality = GlassQuality.minimal;
        maxQuality = GlassQuality.minimal;
        initialQuality = GlassQuality.minimal;
        allowStepUp = false;
        frostStep = false;
      case GlassQualityPreference.batterySaver:
        adaptive = false;
        minQuality = GlassQuality.minimal;
        maxQuality = GlassQuality.minimal;
        initialQuality = GlassQuality.minimal;
        allowStepUp = false;
        frostStep = false;
    }

    final bool premiumActive =
        maxQuality == GlassQuality.premium && !reduceMotion;
    final bool lowPower =
        cap.isPowerSaveMode ||
        preference == GlassQualityPreference.batterySaver;
    final bool minimalOnly =
        maxQuality == GlassQuality.minimal ||
        preference == GlassQualityPreference.minimal;

    // Premium shader complexity is opt-in. Automatic mode keeps adaptive
    // quality negotiation for hero surfaces while controls, overlays and the
    // floating tab bar use the fast single-pass shader.
    final bool explicitPremium =
        preference == GlassQualityPreference.premium &&
        ceiling == GlassQuality.premium &&
        !reduceMotion &&
        !lowPower;
    // Automatic keeps controls and the tab bar on the lightest glass tier.
    // Measured on Android GLES, the standard single-pass shader costs roughly
    // 2-3x more raster time per frame during tab and page transitions.
    final bool explicitStandard = preference == GlassQualityPreference.standard;
    final GlassQuality controlQuality = minimalOnly
        ? GlassQuality.minimal
        : (explicitPremium
              ? GlassQuality.premium
              : (explicitStandard
                    ? GlassQuality.standard
                    : GlassQuality.minimal));

    final warmupPremium = switch (tier) {
      GlassPerformanceTier.high => 20.0,
      GlassPerformanceTier.balanced => 18.0,
      GlassPerformanceTier.constrained => 16.0,
    };
    final warmupStandard = switch (tier) {
      GlassPerformanceTier.high => 28.0,
      GlassPerformanceTier.balanced => 26.0,
      GlassPerformanceTier.constrained => 24.0,
    };

    return GlassPerformanceConfig(
      tier: tier,
      adaptive: adaptive,
      minQuality: minQuality,
      maxQuality: maxQuality,
      initialQuality: initialQuality,
      targetFrameMs: 16,
      adaptToDisplayRefreshRate: true,
      allowStepUp: allowStepUp,
      frostStep: frostStep,
      warmupPremiumThresholdMs: warmupPremium,
      warmupStandardThresholdMs: warmupStandard,
      minimalOpacity: 0.55,
      enablePremiumLensWarp: premiumActive && explicitPremium,
      enableHighQualityMasking: premiumActive && explicitPremium,
      enableDynamicLighting:
          premiumActive &&
          explicitPremium &&
          !cap.isLowRamDevice &&
          !minimalOnly,
      enableGlassShaders: maxQuality != GlassQuality.minimal && !lowPower,
      controlQuality: controlQuality,
      tabBarIndicatorQuality: controlQuality,
      tabBarBackgroundQuality:
          minimalOnly || controlQuality == GlassQuality.minimal
          ? GlassQuality.minimal
          : GlassQuality.standard,
      ceiling: ceiling,
      reason: reason,
    );
  }

  /// Builds the package adaptive engine configuration.
  GlassAdaptiveScopeConfig toPackageConfig({
    void Function(GlassAdaptiveDiagnostic)? onDiagnostic,
    void Function(GlassQuality from, GlassQuality to)? onQualityChanged,
    bool debugLogDiagnostics = false,
  }) {
    return GlassAdaptiveScopeConfig(
      minQuality: minQuality,
      maxQuality: maxQuality,
      initialQuality: initialQuality,
      targetFrameMs: targetFrameMs,
      adaptToDisplayRefreshRate: adaptToDisplayRefreshRate,
      allowStepUp: allowStepUp,
      warmupPremiumThresholdMs: warmupPremiumThresholdMs,
      warmupStandardThresholdMs: warmupStandardThresholdMs,
      frostStep: frostStep,
      minimalOpacity: minimalOpacity,
      onDiagnostic: onDiagnostic,
      onQualityChanged: onQualityChanged,
      debugLogDiagnostics: debugLogDiagnostics,
    );
  }

  int effectiveTargetFrameMs(double refreshRateHz) {
    if (!adaptToDisplayRefreshRate || refreshRateHz <= 60) return targetFrameMs;
    return (1000 / refreshRateHz).round().clamp(6, targetFrameMs);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassPerformanceConfig &&
          tier == other.tier &&
          adaptive == other.adaptive &&
          minQuality == other.minQuality &&
          maxQuality == other.maxQuality &&
          initialQuality == other.initialQuality &&
          targetFrameMs == other.targetFrameMs &&
          adaptToDisplayRefreshRate == other.adaptToDisplayRefreshRate &&
          allowStepUp == other.allowStepUp &&
          frostStep == other.frostStep &&
          warmupPremiumThresholdMs == other.warmupPremiumThresholdMs &&
          warmupStandardThresholdMs == other.warmupStandardThresholdMs &&
          minimalOpacity == other.minimalOpacity &&
          enablePremiumLensWarp == other.enablePremiumLensWarp &&
          enableHighQualityMasking == other.enableHighQualityMasking &&
          enableDynamicLighting == other.enableDynamicLighting &&
          enableGlassShaders == other.enableGlassShaders &&
          controlQuality == other.controlQuality &&
          tabBarIndicatorQuality == other.tabBarIndicatorQuality &&
          tabBarBackgroundQuality == other.tabBarBackgroundQuality &&
          ceiling == other.ceiling &&
          reason == other.reason;

  @override
  int get hashCode => Object.hashAll([
    tier,
    adaptive,
    minQuality,
    maxQuality,
    initialQuality,
    targetFrameMs,
    adaptToDisplayRefreshRate,
    allowStepUp,
    frostStep,
    warmupPremiumThresholdMs,
    warmupStandardThresholdMs,
    minimalOpacity,
    enablePremiumLensWarp,
    enableHighQualityMasking,
    enableDynamicLighting,
    enableGlassShaders,
    controlQuality,
    tabBarIndicatorQuality,
    tabBarBackgroundQuality,
    ceiling,
    reason,
  ]);
}
