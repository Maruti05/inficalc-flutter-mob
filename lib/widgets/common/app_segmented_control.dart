import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';
import 'app_surface.dart';

class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

enum AppSegmentedLayout {
  /// Compact text pills (settings tabs, unit toggles).
  compact,

  /// Equal-width tiles with a stacked icon and label (category selectors).
  tile,
}

/// Shared segmented tab/toggle control.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.layout = AppSegmentedLayout.compact,
    this.expanded = false,
    this.height,
    this.spacing = 4,
    this.dense = true,
    this.selectedColor,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final AppSegmentedLayout layout;
  final bool expanded;
  final double? height;
  final double spacing;
  final bool dense;
  final Color? selectedColor;
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;

  bool get _isTile => layout == AppSegmentedLayout.tile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = selectedColor ?? colorScheme.primary;
    final unselectedBackground = _isTile
        ? colorScheme.surfaceContainerLowest
        : colorScheme.surfaceContainerHigh;
    final effectiveHeight = height ?? (_isTile ? 50.0 : null);

    Widget buildItem(int index) {
      final segment = segments[index];
      final isSelected = segment.value == selected;
      final button = _SegmentButton<T>(
        segment: segment,
        isSelected: isSelected,
        isTile: _isTile,
        dense: dense,
        selectedColor: accent,
        selectedBackgroundColor: selectedBackgroundColor,
        selectedBorderColor: selectedBorderColor,
        unselectedBackgroundColor: unselectedBackground,
        onTap: () {
          if (!isSelected) onChanged(segment.value);
        },
      );
      return Padding(
        padding: EdgeInsets.only(left: index == 0 ? 0 : spacing),
        child: effectiveHeight != null
            ? SizedBox(height: effectiveHeight, child: button)
            : button,
      );
    }

    if (expanded || _isTile) {
      return Row(
        children: [
          for (var i = 0; i < segments.length; i++)
            Expanded(child: buildItem(i)),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < segments.length; i++) buildItem(i)],
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.isSelected,
    required this.isTile,
    required this.dense,
    required this.selectedColor,
    required this.unselectedBackgroundColor,
    required this.onTap,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
  });

  final AppSegment<T> segment;
  final bool isSelected;
  final bool isTile;
  final bool dense;
  final Color selectedColor;
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;
  final Color unselectedBackgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final labelColor = isSelected
        ? selectedColor
        : colorScheme.onSurfaceVariant;

    if (isTile) {
      return AppSurface(
        variant: AppSurfaceVariant.plain,
        animated: true,
        selected: isSelected,
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        color: isSelected
            ? (selectedBackgroundColor ?? selectedColor.withValues(alpha: 0.12))
            : unselectedBackgroundColor,
        border: Border.all(
          color: isSelected
              ? (selectedBorderColor ?? selectedColor.withValues(alpha: 0.5))
              : colorScheme.onSurfaceVariant.withValues(alpha: 0.12),
          width: isSelected ? 2 : 1,
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (segment.icon != null)
              Icon(segment.icon, size: isSelected ? 20 : 18, color: labelColor),
            if (segment.icon != null) const SizedBox(height: 2),
            Text(
              segment.label,
              style: CosmicTypography.inter.copyWith(
                fontSize: isSelected ? 9 : 8.5,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                letterSpacing: 0.8,
                color: labelColor,
              ),
            ),
          ],
        ),
      );
    }

    final labelStyle = CosmicTypography.inter.copyWith(
      fontSize: dense ? 10 : 11,
      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      color: isSelected
          ? selectedColor
          : (dense ? colorScheme.onSurface : colorScheme.onSurfaceVariant),
    );

    return AppSurface(
      variant: AppSurfaceVariant.plain,
      animated: true,
      selected: isSelected,
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusSmall),
      color: isSelected
          ? (selectedBackgroundColor ?? selectedColor.withValues(alpha: 0.2))
          : unselectedBackgroundColor,
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 12,
        vertical: dense ? 5 : 6,
      ),
      alignment: Alignment.center,
      child: segment.icon == null
          ? Text(segment.label, style: labelStyle)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  segment.icon,
                  size: dense ? 14 : 16,
                  color: labelStyle.color,
                ),
                const SizedBox(width: 4),
                Text(segment.label, style: labelStyle),
              ],
            ),
    );
  }
}
