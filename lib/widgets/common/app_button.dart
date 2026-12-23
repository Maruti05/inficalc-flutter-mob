import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';
import 'app_surface.dart';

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

/// Shared button used across the app.
///
/// Variants cover filled, gradient, tonal, outlined, ghost and destructive
/// actions, with loading/disabled states and optional icons. Visuals are
/// delegated to [AppSurface] so a future Liquid Glass theme applies here too.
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
    final isDark = theme.brightness == Brightness.dark;
    final isDisabled = onPressed == null && !isLoading;

    final Color background;
    final Color foreground;
    final Gradient? gradient;
    final Border? border;
    final List<BoxShadow>? boxShadow;

    switch (variant) {
      case AppButtonVariant.primary:
        background = colorScheme.primary;
        foreground = colorScheme.onPrimary;
        gradient = null;
        border = null;
        boxShadow = null;
      case AppButtonVariant.prominent:
        background = Colors.transparent;
        foreground = Colors.white;
        gradient = LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        border = null;
        boxShadow = [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ];
      case AppButtonVariant.tonal:
        background = colorScheme.primary.withValues(alpha: 0.12);
        foreground = colorScheme.primary;
        gradient = null;
        border = null;
        boxShadow = null;
      case AppButtonVariant.outline:
        background = Colors.transparent;
        foreground = colorScheme.primary;
        gradient = null;
        border = Border.all(color: colorScheme.primary.withValues(alpha: 0.4));
        boxShadow = null;
      case AppButtonVariant.ghost:
        background = Colors.transparent;
        foreground = colorScheme.onSurfaceVariant;
        gradient = null;
        border = null;
        boxShadow = null;
      case AppButtonVariant.neutral:
        background = isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.05);
        foreground = colorScheme.onSurface;
        gradient = null;
        border = Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.1),
        );
        boxShadow = null;
      case AppButtonVariant.danger:
        background = const Color(0xFFC62828);
        foreground = Colors.white;
        gradient = null;
        border = null;
        boxShadow = null;
      case AppButtonVariant.dangerTonal:
        background = Colors.red.withValues(alpha: 0.1);
        foreground = Colors.redAccent;
        gradient = null;
        border = Border.all(color: Colors.red.withValues(alpha: 0.3));
        boxShadow = null;
    }

    final fg = foregroundColor ?? foreground;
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

    Widget button = AppSurface(
      variant: AppSurfaceVariant.plain,
      onTap: isLoading ? null : onPressed,
      onLongPress: isLoading ? null : onLongPress,
      width: expanded ? double.infinity : null,
      height: _height,
      padding: padding ?? _defaultPadding,
      borderRadius: radius,
      color: background,
      gradient: gradient,
      border: border,
      boxShadow: boxShadow,
      alignment: Alignment.center,
      semanticLabel: semanticLabel ?? (label == null ? tooltip : null),
      child: content,
    );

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

/// Shared icon button with consistent hit area and styling.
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

    final Color? backgroundColor;
    final Color foreground;
    switch (variant) {
      case AppIconButtonVariant.plain:
        backgroundColor = null;
        foreground = color ?? colorScheme.onSurface;
      case AppIconButtonVariant.tonal:
        backgroundColor = colorScheme.primary.withValues(alpha: 0.1);
        foreground = color ?? colorScheme.primary;
      case AppIconButtonVariant.filled:
        backgroundColor = colorScheme.primary;
        foreground = color ?? colorScheme.onPrimary;
      case AppIconButtonVariant.danger:
        backgroundColor = Colors.red.withValues(alpha: 0.1);
        foreground = color ?? Colors.redAccent;
    }

    return IconButton(
      icon: Icon(icon, size: iconSize),
      onPressed: onPressed,
      tooltip: tooltip ?? semanticLabel,
      style: IconButton.styleFrom(
        foregroundColor: foreground,
        disabledForegroundColor: foreground.withValues(alpha: 0.38),
        backgroundColor: backgroundColor,
        shape: const CircleBorder(),
        minimumSize: Size.square(minSize),
        padding: padding ?? const EdgeInsets.all(6),
        iconSize: iconSize,
      ),
    );
  }
}
