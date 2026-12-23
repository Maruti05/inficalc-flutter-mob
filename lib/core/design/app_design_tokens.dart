import 'package:material_ui/material_ui.dart';

/// Structural design tokens shared by every reusable component.
///
/// Kept as a [ThemeExtension] so a future Liquid Glass theme can be swapped in
/// by changing tokens (blur, tint, radii, surface treatment) instead of
/// touching screens or individual widgets.
@immutable
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    this.radiusSmall = 8,
    this.radiusMedium = 12,
    this.radiusLarge = 16,
    this.radiusXLarge = 24,
    this.radiusPill = 999,
    this.screenPadding = const EdgeInsets.all(24),
    this.cardPadding = const EdgeInsets.all(24),
    this.fastDuration = const Duration(milliseconds: 150),
    this.normalDuration = const Duration(milliseconds: 300),
    this.glassEnabled = false,
    this.glassBlur = 24,
    this.glassTintOpacity = 0.08,
    this.glassBorderOpacity = 0.12,
  });

  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;
  final double radiusXLarge;
  final double radiusPill;

  final EdgeInsets screenPadding;
  final EdgeInsets cardPadding;

  final Duration fastDuration;
  final Duration normalDuration;

  /// Reserved for the upcoming Liquid Glass theme. When `true`, components
  /// built on [AppSurface] can render blurred, translucent surfaces.
  final bool glassEnabled;
  final double glassBlur;
  final double glassTintOpacity;
  final double glassBorderOpacity;

  static const AppDesignTokens fallback = AppDesignTokens();

  @override
  AppDesignTokens copyWith({
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    double? radiusXLarge,
    double? radiusPill,
    EdgeInsets? screenPadding,
    EdgeInsets? cardPadding,
    Duration? fastDuration,
    Duration? normalDuration,
    bool? glassEnabled,
    double? glassBlur,
    double? glassTintOpacity,
    double? glassBorderOpacity,
  }) {
    return AppDesignTokens(
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      radiusXLarge: radiusXLarge ?? this.radiusXLarge,
      radiusPill: radiusPill ?? this.radiusPill,
      screenPadding: screenPadding ?? this.screenPadding,
      cardPadding: cardPadding ?? this.cardPadding,
      fastDuration: fastDuration ?? this.fastDuration,
      normalDuration: normalDuration ?? this.normalDuration,
      glassEnabled: glassEnabled ?? this.glassEnabled,
      glassBlur: glassBlur ?? this.glassBlur,
      glassTintOpacity: glassTintOpacity ?? this.glassTintOpacity,
      glassBorderOpacity: glassBorderOpacity ?? this.glassBorderOpacity,
    );
  }

  @override
  AppDesignTokens lerp(ThemeExtension<AppDesignTokens>? other, double t) {
    if (other is! AppDesignTokens) return this;
    return AppDesignTokens(
      radiusSmall: lerpDouble(radiusSmall, other.radiusSmall, t),
      radiusMedium: lerpDouble(radiusMedium, other.radiusMedium, t),
      radiusLarge: lerpDouble(radiusLarge, other.radiusLarge, t),
      radiusXLarge: lerpDouble(radiusXLarge, other.radiusXLarge, t),
      radiusPill: lerpDouble(radiusPill, other.radiusPill, t),
      screenPadding: EdgeInsets.lerp(screenPadding, other.screenPadding, t)!,
      cardPadding: EdgeInsets.lerp(cardPadding, other.cardPadding, t)!,
      fastDuration: Duration(
        milliseconds: lerpDouble(
          fastDuration.inMilliseconds.toDouble(),
          other.fastDuration.inMilliseconds.toDouble(),
          t,
        ).round(),
      ),
      normalDuration: Duration(
        milliseconds: lerpDouble(
          normalDuration.inMilliseconds.toDouble(),
          other.normalDuration.inMilliseconds.toDouble(),
          t,
        ).round(),
      ),
      glassEnabled: t < 0.5 ? glassEnabled : other.glassEnabled,
      glassBlur: lerpDouble(glassBlur, other.glassBlur, t),
      glassTintOpacity: lerpDouble(glassTintOpacity, other.glassTintOpacity, t),
      glassBorderOpacity: lerpDouble(
        glassBorderOpacity,
        other.glassBorderOpacity,
        t,
      ),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

/// Common spacing scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;
}

extension AppDesignContext on BuildContext {
  /// Nearest design tokens (falls back to defaults when a test or legacy
  /// theme doesn't install [AppDesignTokens]).
  AppDesignTokens get tokens =>
      Theme.of(this).extension<AppDesignTokens>() ?? AppDesignTokens.fallback;

  /// Returns [base] unless the user asked for reduced motion or animations
  /// are disabled at the platform level.
  Duration motionDuration(Duration base) {
    if (MediaQuery.reduceMotionOf(this) ||
        MediaQuery.disableAnimationsOf(this)) {
      return Duration.zero;
    }
    return base;
  }
}
