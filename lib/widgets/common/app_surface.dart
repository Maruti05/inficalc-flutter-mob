import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';

enum AppSurfaceVariant { card, panel, input, control, glass, plain }

/// Token-driven surface used by every card, panel, chip and dialog.
///
/// This is the single place that decides how surfaces look. When the app moves
/// to Liquid Glass, set [AppDesignTokens.glassEnabled] / update this widget and
/// every consumer follows automatically.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    this.variant = AppSurfaceVariant.card,
    this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.constraints,
    this.alignment,
    this.color,
    this.gradient,
    this.borderRadius,
    this.border,
    this.boxShadow,
    this.blurSigma,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.semanticLabel,
    this.animated = false,
    this.clipBehavior = Clip.none,
  });

  final AppSurfaceVariant variant;
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final AlignmentGeometry? alignment;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final double? blurSigma;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final String? semanticLabel;
  final bool animated;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = context.tokens;
    final isDark = theme.brightness == Brightness.dark;

    final radius =
        borderRadius ??
        BorderRadius.circular(switch (variant) {
          AppSurfaceVariant.card => tokens.radiusXLarge,
          AppSurfaceVariant.panel => tokens.radiusLarge,
          AppSurfaceVariant.input => tokens.radiusMedium,
          AppSurfaceVariant.control => tokens.radiusLarge,
          AppSurfaceVariant.glass => tokens.radiusXLarge,
          AppSurfaceVariant.plain => tokens.radiusMedium,
        });

    final wantsGlass =
        variant == AppSurfaceVariant.glass ||
        (tokens.glassEnabled &&
            (variant == AppSurfaceVariant.card ||
                variant == AppSurfaceVariant.panel));
    final useBlur = wantsGlass || blurSigma != null;

    final defaultColor = switch (variant) {
      AppSurfaceVariant.card => colorScheme.surfaceContainerLowest,
      AppSurfaceVariant.panel => colorScheme.surfaceContainerHigh.withValues(
        alpha: 0.8,
      ),
      AppSurfaceVariant.input => colorScheme.surfaceContainerLow,
      AppSurfaceVariant.control =>
        isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.05),
      AppSurfaceVariant.glass =>
        isDark
            ? Colors.white.withValues(alpha: tokens.glassTintOpacity)
            : Colors.white.withValues(alpha: 0.85),
      AppSurfaceVariant.plain => Colors.transparent,
    };

    final defaultBorder = switch (variant) {
      AppSurfaceVariant.input => Border.all(color: colorScheme.outlineVariant),
      AppSurfaceVariant.glass => Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: tokens.glassBorderOpacity)
            : Colors.black.withValues(alpha: tokens.glassBorderOpacity * 0.5),
      ),
      _ => null,
    };

    final Color? resolvedColor;
    if (gradient != null) {
      resolvedColor = null;
    } else if (color != null) {
      resolvedColor = color;
    } else if (wantsGlass) {
      resolvedColor = isDark
          ? Colors.white.withValues(alpha: tokens.glassTintOpacity)
          : Colors.white.withValues(alpha: 0.85);
    } else {
      resolvedColor = defaultColor;
    }
    final resolvedBorder =
        border ??
        (wantsGlass && border == null && variant != AppSurfaceVariant.glass
            ? Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: tokens.glassBorderOpacity)
                    : Colors.black.withValues(
                        alpha: tokens.glassBorderOpacity * 0.5,
                      ),
              )
            : defaultBorder);

    final decoration = BoxDecoration(
      color: resolvedColor,
      gradient: gradient,
      borderRadius: radius,
      border: resolvedBorder,
      boxShadow: boxShadow,
    );

    Widget content = child ?? const SizedBox.shrink();
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (alignment != null) {
      content = Align(alignment: alignment!, child: content);
    }
    if (onTap != null || onLongPress != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: content,
        ),
      );
    }

    Widget surface;
    if (animated) {
      surface = AnimatedContainer(
        duration: context.motionDuration(tokens.normalDuration),
        curve: Curves.easeOutCubic,
        width: width,
        height: height,
        constraints: constraints,
        decoration: decoration,
        clipBehavior: clipBehavior,
        child: content,
      );
    } else {
      surface = Container(
        width: width,
        height: height,
        constraints: constraints,
        decoration: decoration,
        clipBehavior: clipBehavior,
        child: content,
      );
    }

    if (useBlur) {
      final sigma = blurSigma ?? tokens.glassBlur;
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: surface,
        ),
      );
    }

    if (margin != null) {
      surface = Padding(padding: margin!, child: surface);
    }

    if (semanticLabel != null || selected) {
      surface = Semantics(
        label: semanticLabel,
        button: onTap != null || onLongPress != null,
        selected: selected,
        child: surface,
      );
    }

    return surface;
  }
}

/// Standard content card.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.color,
    this.gradient,
    this.border,
    this.boxShadow,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? color;
  final Gradient? gradient;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      variant: AppSurfaceVariant.card,
      padding: padding ?? context.tokens.cardPadding,
      margin: margin,
      borderRadius: borderRadius,
      color: color,
      gradient: gradient,
      border: border,
      boxShadow: boxShadow,
      onTap: onTap,
      onLongPress: onLongPress,
      child: child,
    );
  }
}

/// Modal dialog container with a blurred/translucent background.
///
/// The only place that renders dialog glass today, making the future Liquid
/// Glass upgrade a single-widget change.
class AppDialogSurface extends StatelessWidget {
  const AppDialogSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(32),
    this.margin = const EdgeInsets.symmetric(horizontal: 24),
    this.radius = 24,
    this.blurSigma = 24,
    this.boxShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final double blurSigma;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppSurface(
        variant: AppSurfaceVariant.glass,
        margin: margin,
        padding: padding,
        borderRadius: BorderRadius.circular(radius),
        blurSigma: blurSigma,
        boxShadow: boxShadow,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}

/// Centered empty-state message with an icon.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: CosmicTypography.inter.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: CosmicTypography.inter.copyWith(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: AppSpacing.xl),
            action!,
          ],
        ],
      ),
    );
  }
}
