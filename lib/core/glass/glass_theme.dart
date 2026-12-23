import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'glass_config.dart';

/// Builds the app's Liquid Glass theme from the selected style preset.
///
/// All glass widgets consume this via `LiquidGlassWidgets.wrap`, so changing
/// optics/interaction physics happens here rather than per screen.
GlassThemeData buildGlassThemeData(GlassQualityPreference preference) {
  // iOS 27 calibrated optics are the primary visual reference.
  return const GlassThemeData.ios27(
    interaction: GlassInteractionSettings(
      stretch: 0.42,
      interactionScale: 1.14,
      resistance: 0.018,
      anchorStretch: true,
    ),
  );
}
