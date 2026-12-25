import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

enum AppButtonVariant {
  primary,
  prominent,
  tonal,
  outline,
  ghost,
  neutral,
  danger,
  dangerTonal,
}

enum AppButtonSize { small, medium, large }

/// Shared Liquid Glass button used across the app.
///
/// Backed by the package's [GlassButton.custom] (jelly spring press, glow,
/// specular highlight) with automatic solid fallback in battery-saver /
/// reduced-transparency mode.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.onLongPress,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.expanded = false,
    this.borderRadius,
    this.padding,
    this.textStyle,
    this.foregroundColor,
    this.tooltip,
    this.semanticLabel,
  }) : assert(
         label != null || icon != null,
         'AppButton needs a label, an icon or both',
       );

  final String? label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool expanded;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final Color? foregroundColor;
  final String? tooltip;
  final String? semanticLabel;

  double get _height => switch (size) {
    AppButtonSize.small => 36,
    AppButtonSize.medium => 46,
    AppButtonSize.large => 52,
  };

  EdgeInsetsGeometry get _defaultPadding => switch (size) {
    AppButtonSize.small => const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
    AppButtonSize.medium => const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 10,
    ),
    AppButtonSize.large => const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 12,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = context.tokens;
    final runtime = context.glassRuntime;
    final isDisabled = onPressed == null && !isLoading;

    final GlassButtonStyle glassStyle;
    final Color? tintColor;
    Color? fg = foregroundColor;
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.prominent:
        glassStyle = GlassButtonStyle.prominent;
        tintColor = colorScheme.primary;
        fg ??= Colors.white;
      case AppButtonVariant.tonal:
        glassStyle = GlassButtonStyle.filled;
        tintColor = colorScheme.primary;
        fg ??= colorScheme.primary;
      case AppButtonVariant.outline:
        glassStyle = GlassButtonStyle.clear;
        tintColor = null;
        fg ??= colorScheme.primary;
      case AppButtonVariant.ghost:
        glassStyle = GlassButtonStyle.transparent;
        tintColor = null;
        fg ??= colorScheme.onSurfaceVariant;
      case AppButtonVariant.neutral:
        glassStyle = GlassButtonStyle.filled;
        tintColor = null;
        fg ??= colorScheme.onSurface;
      case AppButtonVariant.danger:
        glassStyle = GlassButtonStyle.prominent;
        tintColor = const Color(0xFFC62828);
        fg ??= Colors.white;
      case AppButtonVariant.dangerTonal:
        glassStyle = GlassButtonStyle.filled;
        tintColor = Colors.redAccent;
        fg ??= Colors.redAccent;
    }

    final fontSize = switch (size) {
      AppButtonSize.small => 12.0,
      AppButtonSize.medium => 14.0,
      AppButtonSize.large => 15.0,
    };
    final effectiveTextStyle =
        textStyle ??
        CosmicTypography.spaceGrotesk.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: fg,
        );
    final contentColor = effectiveTextStyle.color ?? fg;

    final radius =
        borderRadius ??
        BorderRadius.circular(
          size == AppButtonSize.small ? tokens.radiusSmall : tokens.radiusLarge,
        );

    Widget content;
    if (isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: contentColor),
      );
    } else if (label == null) {
      content = Icon(icon, size: 20, color: contentColor);
    } else {
      content = Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: contentColor),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              label!,
              style: effectiveTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 18, color: contentColor),
          ],
        ],
      );
    }

    Widget button = GlassButton.custom(
      onTap: () {
        if (!isLoading) onPressed?.call();
      },
      enabled: !isDisabled && !isLoading,
      style: glassStyle,
      surfaceStyle: runtime.solidFallback ? GlassSurfaceStyle.solid : null,
      tintColor: tintColor,
      color: context.isSolidRendering ? tintColor : null,
      quality: context.optionalControlQuality,
      shape: LiquidRoundedSuperellipse(borderRadius: radius.topLeft.x),
      width: expanded ? double.infinity : null,
      height: _height,
      label: label ?? semanticLabel ?? tooltip ?? '',
      child: Padding(padding: padding ?? _defaultPadding, child: content),
    );

    if (onLongPress != null) {
      button = GestureDetector(onLongPress: onLongPress, child: button);
    }

    if (isDisabled) {
      button = Opacity(opacity: 0.45, child: button);
    }
    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

enum AppIconButtonVariant { plain, tonal, filled, danger }

/// Shared Liquid Glass icon button with consistent touch target.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = AppIconButtonVariant.plain,
    this.color,
    this.iconSize = 22,
    this.minSize = 44,
    this.padding,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final AppIconButtonVariant variant;
  final Color? color;
  final double iconSize;
  final double minSize;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final runtime = context.glassRuntime;

    final GlassButtonStyle style;
    final Color? tintColor;
    final Color? iconColor;
    switch (variant) {
      case AppIconButtonVariant.plain:
        style = GlassButtonStyle.filled;
        tintColor = null;
        iconColor = color;
      case AppIconButtonVariant.tonal:
        style = GlassButtonStyle.filled;
        tintColor = colorScheme.primary;
        iconColor = color ?? colorScheme.primary;
      case AppIconButtonVariant.filled:
        style = GlassButtonStyle.prominent;
        tintColor = colorScheme.primary;
        iconColor = color ?? Colors.white;
      case AppIconButtonVariant.danger:
        style = GlassButtonStyle.filled;
        tintColor = Colors.redAccent;
        iconColor = color ?? Colors.redAccent;
    }

    Widget button = GlassIconButton(
      icon: Icon(
        icon,
        size: iconSize,
        color: onPressed == null
            ? (iconColor ?? colorScheme.onSurface).withValues(alpha: 0.38)
            : iconColor,
      ),
      onPressed: onPressed,
      size: minSize,
      iconSize: iconSize,
      style: style,
      surfaceStyle: runtime.solidFallback ? GlassSurfaceStyle.solid : null,
      tintColor: tintColor,
      color: context.isSolidRendering ? tintColor : null,
      quality: context.optionalControlQuality,
      iconColor: iconColor,
      semanticLabel: semanticLabel ?? tooltip,
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
