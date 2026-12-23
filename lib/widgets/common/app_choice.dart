import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';
import 'app_surface.dart';

/// Shared selectable chip used for formula selection and category filters.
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
    final tokens = context.tokens;
    final isDark = theme.brightness == Brightness.dark;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    final labelStyle =
        (monospace ? CosmicTypography.robotoMono : CosmicTypography.inter)
            .copyWith(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: selected ? primary : onSurfaceVariant,
            );

    final chip = ChoiceChip(
      avatar:
          avatar ??
          (icon != null
              ? Icon(
                  icon,
                  size: 16,
                  color: selected ? primary : onSurfaceVariant,
                )
              : null),
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: primary.withValues(alpha: 0.18),
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        side: BorderSide(
          color: selected
              ? primaryWithAlpha(primary, 0.85)
              : onSurfaceVariant.withValues(alpha: 0.15),
        ),
      ),
      labelStyle: labelStyle,
      padding: dense
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      materialTapTargetSize: dense ? MaterialTapTargetSize.shrinkWrap : null,
      visualDensity: dense ? VisualDensity.compact : null,
      tooltip: tooltip,
    );

    if (semanticLabel == null) return chip;
    return Semantics(label: semanticLabel, child: chip);
  }

  static Color primaryWithAlpha(Color color, double alpha) =>
      color.withValues(alpha: alpha);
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
      color: effectiveColor.withValues(alpha: 0.1),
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
