import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'glass_config.dart';
import 'glass_design_config.dart';

/// Legacy helper retained for callers that only need the app theme.
/// New code should pass a [GlassDesignConfig] directly.
GlassThemeData buildGlassThemeData(GlassQualityPreference preference) {
  return GlassDesignConfig.ios27.toThemeData();
}
