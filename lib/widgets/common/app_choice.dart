import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';
import 'app_surface.dart';

/// Shared selectable chip backed by the package's Liquid Glass capsule toggle
/// (`GlassToggle.button`) with native spring physics and accessibility.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.icon,
    this.avatar,
    this.monospace = true,
    this.dense = false,
    this.tooltip,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;
  final Widget? avatar;
  final bool monospace;
  final bool dense;
  final String? tooltip;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final runtime = context.glassRuntime;

    final labelStyle =
        (monospace ? CosmicTypography.robotoMono : CosmicTypography.inter)
            .copyWith(fontSize: dense ? 11.5 : 12, fontWeight: FontWeight.bold);

    Widget chip = GlassToggle.button(
      value: selected,
      onChanged: onSelected,
      label: label,
      icon: icon != null ? Icon(icon, size: dense ? 15 : 16) : avatar,
      activeColor: colorScheme.primary,
      labelStyle: labelStyle,
      iconSize: dense ? 15 : 16,
      minHeight: dense ? 34 : 38,
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 12,
        vertical: dense ? 6 : 7,
      ),
      shape: LiquidRoundedSuperellipse(borderRadius: 100),
      surfaceStyle: runtime.solidFallback ? GlassSurfaceStyle.solid : null,
      semanticLabel: semanticLabel ?? tooltip,
      semanticsInMutuallyExclusiveGroup: true,
      enableHaptics: true,
      quality: context.optionalControlQuality,
      stretch: runtime.reduceMotion ? 0 : 0.22,
      interactionScale: runtime.reduceMotion ? 1.0 : 1.03,
    );

    if (tooltip != null) {
      chip = Tooltip(message: tooltip!, child: chip);
    }
    return chip;
  }
}

/// Shared switch backed by [GlassSwitch] with an opaque Material fallback.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final runtime = context.glassRuntime;
    final accent = activeColor ?? colorScheme.primary;

    if (runtime.solidFallback) {
      return Material(
        type: MaterialType.transparency,
        child: SwitchTheme(
          data: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? colorScheme.onPrimary
                  : colorScheme.outline,
            ),
            trackColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? accent
                  : colorScheme.surfaceContainerHighest,
            ),
            trackOutlineColor: WidgetStateProperty.all(
              colorScheme.outlineVariant,
            ),
          ),
          child: Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );
    }

    return GlassSwitch(
      value: value,
      onChanged: onChanged,
      activeColor: accent,
      quality: runtime.controlQuality,
      semanticLabel: semanticLabel,
    );
  }
}

/// Small non-interactive label pill (version, status, staleness).
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  final String label;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final effectiveColor = color ?? colorScheme.primary;
    return AppSurface(
      variant: AppSurfaceVariant.plain,
      padding: padding,
      borderRadius: BorderRadius.circular(tokens.radiusSmall),
      color: effectiveColor.withValues(alpha: 0.12),
      child: Text(
        label,
        style: CosmicTypography.inter.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: effectiveColor,
        ),
      ),
    );
  }
}

/// Selectable circular colour swatch.
class AppColorSwatch extends StatelessWidget {
  const AppColorSwatch({
    super.key,
    required this.color,
    required this.selected,
    this.onTap,
    this.size = 22,
    this.tooltip,
  });

  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final swatch = AppSurface(
      variant: AppSurfaceVariant.plain,
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size),
      color: color,
      border: selected
          ? Border.all(color: isDark ? Colors.white : Colors.black, width: 2)
          : null,
      onTap: onTap,
      selected: selected,
      semanticLabel: tooltip,
    );
    if (tooltip == null) return swatch;
    return Tooltip(message: tooltip!, child: swatch);
  }
}
