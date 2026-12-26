import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

/// Shared native iOS 26/27 pull-down selector backed by the package's
/// [GlassPullDownButton] + [GlassMenu] (teardrop morph, continuous swipe
/// selection, checkmark state and screen-reader selection semantics).
///
/// Inside a solid card / list tile the trigger automatically inherits the
/// shader-free solid button style; battery mode forces solid fallback.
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
    this.menuWidth = 240,
    this.buttonHeight,
    this.buttonWidth,
    this.icon,
    this.iconOf,
    this.subtitleOf,
    this.subtitleStyle,
    this.semanticLabel,
    this.useRootOverlay = true,
    this.expanded = false,
  });

  final T value;
  final List<T> items;
  final String Function(T) labelOf;

  /// Optional secondary line shown under each menu row (not on the trigger).
  final String? Function(T)? subtitleOf;
  final TextStyle? subtitleStyle;
  final ValueChanged<T>? onChanged;
  final TextStyle? style;
  final Color? iconColor;
  final double iconSize;
  final Color? dropdownColor;
  final bool isDense;
  final double menuWidth;
  final double? buttonHeight;
  final double? buttonWidth;
  final Widget? icon;
  final IconData? Function(T value)? iconOf;
  final String? semanticLabel;
  final bool useRootOverlay;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final runtime = context.glassRuntime;

    Widget buildTrigger(double? width) => GlassPullDownButton(
      label: labelOf(value),
      buttonWidth: width,
      icon:
          icon ??
          Icon(
            Icons.unfold_more_rounded,
            size: iconSize,
            color: iconColor ?? colorScheme.onSurfaceVariant,
          ),
      semanticLabel: semanticLabel ?? 'Select option',
      buttonHeight: buttonHeight ?? (isDense ? 36 : 42),
      menuWidth: menuWidth,
      menuBorderRadius: 28,
      menuPadding: const EdgeInsets.symmetric(horizontal: 12),
      useRootOverlay: useRootOverlay,
      quality: runtime.controlQuality,
      items: [
        for (final item in items)
          GlassMenuItem(
            title: labelOf(item),
            subtitle: subtitleOf?.call(item),
            subtitleStyle:
                subtitleStyle ??
                CosmicTypography.robotoMono.copyWith(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
            icon: iconOf != null
                ? Icon(
                    iconOf!(item),
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  )
                : null,
            titleStyle:
                style ??
                CosmicTypography.inter.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
            trailing: item == value
                ? Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  )
                : null,
            semanticsSelected: item == value,
            onTap: () {
              if (item != value) onChanged?.call(item);
            },
          ),
      ],
    );

    Widget trigger = expanded && buttonWidth == null
        ? LayoutBuilder(
            builder: (context, constraints) => buildTrigger(
              constraints.hasBoundedWidth ? constraints.maxWidth : null,
            ),
          )
        : buildTrigger(buttonWidth);

    if (runtime.solidFallback) {
      trigger = InheritedGlassSurfaceStyle(
        surfaceStyle: GlassSurfaceStyle.solid,
        child: trigger,
      );
    }
    return trigger;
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
      quality: runtime.controlQuality,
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
