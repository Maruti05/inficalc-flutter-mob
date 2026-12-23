import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/glass/glass_tokens.dart';
import '../../core/theme.dart';

enum AppSurfaceVariant { card, panel, input, control, glass, plain }

/// Token-driven surface used by every card, panel, chip and dialog.
///
/// Content cards and panels use the package's shader-free
/// [GlassSurfaceStyle.solid] iOS inset-grouped cards; focal surfaces use real
/// [GlassContainer] Liquid Glass. In battery-saver / reduce-transparency mode
/// every surface resolves to solid automatically.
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

  bool get _useLegacyContainer =>
      variant == AppSurfaceVariant.plain ||
      variant == AppSurfaceVariant.control ||
      gradient != null ||
      boxShadow != null ||
      animated ||
      constraints != null ||
      border != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = context.tokens;
    final runtime = context.glassRuntime;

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

    Widget result;

    if (_useLegacyContainer) {
      result = _buildLegacySurface(context, colorScheme, tokens, radius);
    } else {
      final shape = GlassShapes.rounded(radius.topLeft.x);
      final isGlass =
          variant == AppSurfaceVariant.glass && !runtime.solidFallback;
      final defaultColor = variant == AppSurfaceVariant.card
          ? colorScheme.surfaceContainerLowest
          : colorScheme.surfaceContainerHigh.withValues(alpha: 0.86);
      final resolvedColor = color ?? defaultColor;

      Widget surface;
      if (isGlass) {
        surface = GlassContainer(
          shape: shape,
          useOwnLayer: true,
          settings: blurSigma != null
              ? LiquidGlassSettings(blur: blurSigma!)
              : null,
          width: width,
          height: height,
          padding: padding,
          margin: margin,
          alignment: alignment,
          clipBehavior: clipBehavior,
          child: child ?? const SizedBox.shrink(),
        );
      } else {
        surface = GlassContainer.card(
          surfaceStyle: GlassSurfaceStyle.solid,
          shape: shape,
          width: width,
          height: height,
          padding: padding,
          margin: margin,
          color: resolvedColor,
          clipBehavior: clipBehavior,
          child: child ?? const SizedBox.shrink(),
        );
      }

      if (onTap != null || onLongPress != null) {
        surface = Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: surface,
          ),
        );
      }
      result = surface;
    }

    if (semanticLabel != null || selected) {
      result = Semantics(
        label: semanticLabel,
        button: onTap != null || onLongPress != null,
        selected: selected,
        child: result,
      );
    }
    return result;
  }

  Widget _buildLegacySurface(
    BuildContext context,
    ColorScheme colorScheme,
    AppDesignTokens tokens,
    BorderRadius radius,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.85),
      AppSurfaceVariant.plain => Colors.transparent,
    };
    final resolvedColor = gradient != null ? null : (color ?? defaultColor);

    final decoration = BoxDecoration(
      color: resolvedColor,
      gradient: gradient,
      borderRadius: radius,
      border: border,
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

    if (margin != null) {
      surface = Padding(padding: margin!, child: surface);
    }
    return surface;
  }
}

/// Standard content card (solid inset-grouped iOS card, zero shader cost).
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

/// Modal dialog container using the package's Liquid Glass surface.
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
