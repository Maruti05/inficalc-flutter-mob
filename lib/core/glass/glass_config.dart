import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// User-selectable rendering quality / battery preference.
///
/// Map to the PRD's rendering levels:
/// - [automatic]  -> adaptive L1/L2/L3 via [GlassAdaptiveScope] (default)
/// - [premium]    -> Level 1 (full shaders / refraction)
/// - [standard]   -> Level 2 (single-pass lightweight shader)
/// - [minimal]    -> Level 3 (BackdropFilter frosted fallback)
/// - [batterySaver] -> Level 4 (opaque solid surfaces, zero glass shaders)
enum GlassQualityPreference {
  automatic,
  premium,
  standard,
  minimal,
  batterySaver,
}

/// Quality ordering for caps and comparisons. The package's enum declaration
/// order is not a ranking (`standard` is declared before `premium`), so never
/// compare [GlassQuality.index] directly.
extension GlassQualityRank on GlassQuality {
  /// Higher is better: premium > standard > minimal.
  int get rank => switch (this) {
    GlassQuality.premium => 3,
    GlassQuality.standard => 2,
    GlassQuality.minimal => 1,
  };
}

extension GlassQualityPreferenceX on GlassQualityPreference {
  String get label => switch (this) {
    GlassQualityPreference.automatic => 'AUTO',
    GlassQualityPreference.premium => 'PREMIUM',
    GlassQualityPreference.standard => 'STANDARD',
    GlassQualityPreference.minimal => 'MINIMAL',
    GlassQualityPreference.batterySaver => 'BATTERY',
  };

  String get description => switch (this) {
    GlassQualityPreference.automatic =>
      'Adapts to device GPU performance automatically',
    GlassQualityPreference.premium =>
      'Full refraction, chromatic aberration and specular highlights',
    GlassQualityPreference.standard => 'Balanced single-pass glass shader',
    GlassQualityPreference.minimal => 'Lightweight frosted blur only',
    GlassQualityPreference.batterySaver =>
      'Solid surfaces, no glass shaders or blur (Level 4)',
  };

  bool get isSolidOnly => this == GlassQualityPreference.batterySaver;

  GlassQuality? get fixedQuality => switch (this) {
    GlassQualityPreference.automatic => null,
    GlassQualityPreference.premium => GlassQuality.premium,
    GlassQualityPreference.standard => GlassQuality.standard,
    GlassQualityPreference.minimal => GlassQuality.minimal,
    GlassQualityPreference.batterySaver => GlassQuality.minimal,
  };
}

/// Immutable configuration passed to the liquid_glass_widgets adaptive engine.
class GlassQualityConfig {
  const GlassQualityConfig({
    this.adaptive = true,
    this.minQuality = GlassQuality.minimal,
    this.maxQuality = GlassQuality.premium,
    this.initialQuality,
    this.targetFrameMs = 16,
    this.adaptToDisplayRefreshRate = true,
    this.allowStepUp = true,
    this.frostStep = true,
  });

  final bool adaptive;
  final GlassQuality minQuality;
  final GlassQuality maxQuality;
  final GlassQuality? initialQuality;
  final int targetFrameMs;
  final bool adaptToDisplayRefreshRate;
  final bool allowStepUp;
  final bool frostStep;

  static GlassQualityConfig forPreference(GlassQualityPreference pref) {
    switch (pref) {
      case GlassQualityPreference.automatic:
        return const GlassQualityConfig();
      case GlassQualityPreference.premium:
        return const GlassQualityConfig(
          adaptive: false,
          minQuality: GlassQuality.premium,
          maxQuality: GlassQuality.premium,
          initialQuality: GlassQuality.premium,
        );
      case GlassQualityPreference.standard:
        return const GlassQualityConfig(
          adaptive: false,
          minQuality: GlassQuality.standard,
          maxQuality: GlassQuality.standard,
          initialQuality: GlassQuality.standard,
        );
      case GlassQualityPreference.minimal:
        return const GlassQualityConfig(
          adaptive: false,
          minQuality: GlassQuality.minimal,
          maxQuality: GlassQuality.minimal,
          initialQuality: GlassQuality.minimal,
        );
      case GlassQualityPreference.batterySaver:
        return const GlassQualityConfig(
          adaptive: false,
          minQuality: GlassQuality.minimal,
          maxQuality: GlassQuality.minimal,
          initialQuality: GlassQuality.minimal,
          allowStepUp: false,
          frostStep: false,
        );
    }
  }

  GlassAdaptiveScopeConfig toPackageConfig({
    void Function(GlassAdaptiveDiagnostic)? onDiagnostic,
  }) {
    return GlassAdaptiveScopeConfig(
      minQuality: minQuality,
      maxQuality: maxQuality,
      initialQuality: initialQuality,
      targetFrameMs: targetFrameMs,
      adaptToDisplayRefreshRate: adaptToDisplayRefreshRate,
      allowStepUp: allowStepUp,
      frostStep: frostStep,
      onDiagnostic: onDiagnostic,
    );
  }
}
