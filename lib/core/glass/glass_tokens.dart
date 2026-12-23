import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Continuous superellipse geometry matching Apple's Liquid Glass shapes.
abstract final class GlassShapes {
  static const LiquidShape card = LiquidRoundedSuperellipse(borderRadius: 26);
  static const LiquidShape panel = LiquidRoundedSuperellipse(borderRadius: 20);
  static const LiquidShape control = LiquidRoundedSuperellipse(
    borderRadius: 16,
  );
  static const LiquidShape input = LiquidRoundedSuperellipse(borderRadius: 14);
  static const LiquidShape pill = LiquidRoundedSuperellipse(borderRadius: 1000);

  static LiquidShape rounded(double radius) =>
      LiquidRoundedSuperellipse(borderRadius: radius);
}

/// Centralised timing for custom (non-package) motion.
abstract final class GlassDurations {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration background = Duration(seconds: 24);
}
