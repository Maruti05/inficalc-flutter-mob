import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Evaluates hard platform rendering capabilities without device name or RAM
/// heuristics. The package's `GlassAdaptiveScope` performs the actual runtime
/// frame-timing adaptation; this is used for diagnostics only.
class DeviceCapability {
  const DeviceCapability({
    required this.isWeb,
    required this.platform,
    required this.supportsShaderFilters,
  });

  final bool isWeb;
  final TargetPlatform platform;
  final bool supportsShaderFilters;

  static DeviceCapability detect() {
    return DeviceCapability(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
      supportsShaderFilters: ui.ImageFilter.isShaderFilterSupported,
    );
  }

  bool get supportsPremiumRefraction => !isWeb && supportsShaderFilters;
}
