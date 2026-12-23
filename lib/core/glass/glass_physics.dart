import 'package:flutter/physics.dart';

/// Centralised spring physics for custom interactions where the package does
/// not already provide the motion (system haptics/glass buttons use the
/// package's own calibrated LiquidStretch spring).
///
/// Tuned to avoid excessive playful bouncing while remaining tactile.
abstract final class GlassSprings {
  /// Button press / squash spring: quick, firm, minimal overshoot.
  static const SpringDescription press = SpringDescription(
    mass: 0.55,
    stiffness: 620,
    damping: 34,
  );

  /// Release / bounce-back spring: slightly softer, settles quickly.
  static const SpringDescription release = SpringDescription(
    mass: 0.7,
    stiffness: 420,
    damping: 30,
  );

  /// Result display number transition: smooth, barely perceptible overshoot.
  static const SpringDescription display = SpringDescription(
    mass: 0.85,
    stiffness: 360,
    damping: 32,
  );

  /// Panel / segmented control settle.
  static const SpringDescription settle = SpringDescription(
    mass: 0.9,
    stiffness: 250,
    damping: 28,
  );
}
