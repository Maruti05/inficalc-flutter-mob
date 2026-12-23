import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

/// Shared styled dropdown selector (glass-friendly solid well inside cards).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    this.onChanged,
    this.style,
    this.iconColor,
    this.iconSize = 18,
    this.dropdownColor,
    this.isDense = true,
  });

  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T>? onChanged;
  final TextStyle? style;
  final Color? iconColor;
  final double iconSize;
  final Color? dropdownColor;
  final bool isDense;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    return DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isDense: isDense,
        icon: Icon(
          Icons.arrow_drop_down,
          color: iconColor ?? colorScheme.onSurfaceVariant,
          size: iconSize,
        ),
        dropdownColor: dropdownColor ?? colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        style:
            style ??
            CosmicTypography.inter.copyWith(
              fontSize: 13,
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
        onChanged: onChanged == null
            ? null
            : (T? newValue) {
                if (newValue != null) onChanged!(newValue);
              },
        items: [
          for (final item in items)
            DropdownMenuItem<T>(
              value: item,
              child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
    );
  }
}

/// Shared Liquid Glass popover menu for simple action lists.
class AppGlassPopoverMenu extends StatelessWidget {
  const AppGlassPopoverMenu({
    super.key,
    required this.triggerBuilder,
    required this.items,
    this.width = 250,
    this.semanticLabel,
  });

  final Widget Function(BuildContext context, VoidCallback toggle)
  triggerBuilder;
  final List<AppGlassMenuItem> items;
  final double width;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final runtime = context.glassRuntime;
    return GlassPopover(
      triggerBuilder: (context, toggle) => triggerBuilder(context, toggle),
      contentBuilder: (context, close) => Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              _PopoverRow(
                item: item,
                onTap: () {
                  close();
                  item.onTap();
                },
              ),
          ],
        ),
      ),
      popoverWidth: width,
      showArrow: true,
      semanticLabel: semanticLabel,
      quality: runtime.effectiveQuality,
    );
  }
}

class AppGlassMenuItem {
  const AppGlassMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;
}

class _PopoverRow extends StatelessWidget {
  const _PopoverRow({required this.item, required this.onTap});

  final AppGlassMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = item.isDestructive ? Colors.redAccent : colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Icon(item.icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                item.label,
                style: CosmicTypography.inter.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
