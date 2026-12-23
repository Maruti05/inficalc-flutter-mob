import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/theme_provider.dart';

enum AppHapticStrength { selection, light, medium, heavy }

/// Web- and desktop-safe haptic feedback that respects the user's Tactile
/// Engine settings.
abstract final class AppHaptics {
  static bool get isPlatformSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static void fire(AppHapticStrength strength) {
    if (!isPlatformSupported) return;
    final Future<void> result = switch (strength) {
      AppHapticStrength.selection => HapticFeedback.selectionClick(),
      AppHapticStrength.light => HapticFeedback.lightImpact(),
      AppHapticStrength.medium => HapticFeedback.mediumImpact(),
      AppHapticStrength.heavy => HapticFeedback.heavyImpact(),
    };
    unawaited(result);
  }

  /// Uses the user's saved haptic preferences. If [strength] is omitted the
  /// configured intensity (low/medium/high) is used for press feedback.
  static void tap(BuildContext context, {AppHapticStrength? strength}) {
    final prefs = Provider.of<ThemeProvider?>(context, listen: false);
    if (prefs == null || !prefs.hapticFeedback) return;
    if (strength != null) {
      fire(strength);
      return;
    }
    fire(switch (prefs.hapticIntensity) {
      HapticIntensity.low => AppHapticStrength.selection,
      HapticIntensity.medium => AppHapticStrength.light,
      HapticIntensity.high => AppHapticStrength.medium,
    });
  }
}
