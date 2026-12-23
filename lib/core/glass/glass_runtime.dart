import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'glass_config.dart';
import 'glass_design_config.dart';
import 'glass_performance_config.dart';

/// Runtime rendering state shared with every component.
///
/// This is how screens/components decide whether to render full glass, a
/// lightweight tier, or the Level 4 solid fallback without every widget
/// reading preferences or platform APIs.
@immutable
class GlassRuntimeData {
  const GlassRuntimeData({
    this.preference = GlassQualityPreference.automatic,
    this.solidFallback = false,
    this.reduceMotion = false,
    this.effectiveQuality,
    this.design = GlassDesignConfig.ios27,
    this.performance = GlassPerformanceConfig.defaults,
  });

  final GlassQualityPreference preference;
  final bool solidFallback;
  final bool reduceMotion;
  final GlassQuality? effectiveQuality;
  final GlassDesignConfig design;
  final GlassPerformanceConfig performance;

  static const GlassRuntimeData defaults = GlassRuntimeData();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassRuntimeData &&
          preference == other.preference &&
          solidFallback == other.solidFallback &&
          reduceMotion == other.reduceMotion &&
          effectiveQuality == other.effectiveQuality &&
          design == other.design &&
          performance == other.performance;

  @override
  int get hashCode => Object.hash(
    preference,
    solidFallback,
    reduceMotion,
    effectiveQuality,
    design,
    performance,
  );
}

/// Inherited access point for [GlassRuntimeData].
class GlassRuntime extends InheritedWidget {
  const GlassRuntime({super.key, required this.data, required super.child});

  final GlassRuntimeData data;

  static GlassRuntimeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<GlassRuntime>()?.data;
  }

  static GlassRuntimeData of(BuildContext context) {
    return maybeOf(context) ?? GlassRuntimeData.defaults;
  }

  @override
  bool updateShouldNotify(GlassRuntime oldWidget) => oldWidget.data != data;
}

/// Installs [GlassRuntimeData] below MaterialApp (where MediaQuery/Theme are
/// available) by combining the user preference, accessibility settings and the
/// package's adaptive quality state.
class GlassRuntimeScope extends StatelessWidget {
  const GlassRuntimeScope({
    super.key,
    required this.preference,
    this.design = GlassDesignConfig.ios27,
    this.performance = GlassPerformanceConfig.defaults,
    required this.child,
  });

  final GlassQualityPreference preference;
  final GlassDesignConfig design;
  final GlassPerformanceConfig performance;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accessibility = GlassAccessibilityData.of(context);
    final adaptive = GlassAdaptiveScopeData.maybeOf(context);
    final reduceMotion =
        accessibility.reduceMotion || MediaQuery.reduceMotionOf(context);
    final solidFallback =
        preference.isSolidOnly || accessibility.reduceTransparency;

    return GlassRuntime(
      data: GlassRuntimeData(
        preference: preference,
        solidFallback: solidFallback,
        reduceMotion: reduceMotion,
        effectiveQuality: adaptive?.effectiveQuality ?? preference.fixedQuality,
        design: design,
        performance: performance,
      ),
      child: child,
    );
  }
}

extension GlassRuntimeContext on BuildContext {
  GlassRuntimeData get glassRuntime => GlassRuntime.of(this);

  /// Surface style for package widgets. In battery saver / reduce-transparency
  /// mode everything renders as the Level 4 opaque solid fallback.
  GlassSurfaceStyle get resolvedGlassSurfaceStyle => glassRuntime.solidFallback
      ? GlassSurfaceStyle.solid
      : GlassSurfaceStyle.glass;

  bool get isSolidRendering => glassRuntime.solidFallback;

  bool get isReduceMotionEnabled =>
      glassRuntime.reduceMotion ||
      MediaQuery.reduceMotionOf(this) ||
      MediaQuery.disableAnimationsOf(this);
}
