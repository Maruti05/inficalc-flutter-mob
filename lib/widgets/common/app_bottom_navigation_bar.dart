import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';
import '../../services/app_haptics.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// App-wide bottom navigation.
///
/// Glass mode uses the package's native iOS 26/27 floating
/// [GlassTabBar.bottom] capsule with adaptive quality separation (full quality
/// for the moving lens, lightweight standard track) and joins the enclosing
/// [GlassScaffold] hoisted backdrop group for a single shared backdrop read.
///
/// Battery saver / reduce-transparency falls back to a zero-shader transparent
/// elevated bar so the navigation remains fully usable on every device.
class AppBottomNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.popoverItems = const [],
    this.popoverSelectedIndex,
    this.onPopoverSelected,
    this.popoverLabel = 'Science',
    this.popoverIcon = Icons.science_outlined,
    this.popoverSelectedIcon = Icons.science,
    this.height = 62,
    this.verticalPadding = 12,
    this.bottomInset = 0,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Secondary destinations merged into the native pull-down popover attached to
  /// the floating tab bar (for example Math, Physics and Chemistry).
  final List<AppNavItem> popoverItems;
  final int? popoverSelectedIndex;
  final ValueChanged<int>? onPopoverSelected;
  final String popoverLabel;
  final IconData popoverIcon;
  final IconData popoverSelectedIcon;
  final double height;
  final double verticalPadding;

  /// Space kept between the floating pill and the bottom edge, clear of the
  /// system gesture area. Included in [preferredSize] so the shell reserves it.
  final double bottomInset;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + verticalPadding * 2 + bottomInset);

  @override
  Widget build(BuildContext context) {
    final runtime = context.glassRuntime;
    if (runtime.solidFallback) {
      return _SolidTransparentNav(
        items: items,
        selectedIndex: selectedIndex,
        onSelected: onSelected,
        popoverItems: popoverItems,
        popoverSelectedIndex: popoverSelectedIndex,
        onPopoverSelected: onPopoverSelected,
        popoverLabel: popoverLabel,
        popoverIcon: popoverIcon,
        popoverSelectedIcon: popoverSelectedIcon,
        height: height,
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final design = runtime.design;
    final reduceMotion = context.isReduceMotionEnabled;
    final indicatorQuality = runtime.tabBarIndicatorQuality;
    final backgroundQuality = runtime.tabBarBackgroundQuality;

    // GlassScaffold/CupertinoPageScaffold provide no Material ancestor. Wrap
    // the tab bar in a transparent Material so its Text labels get a proper
    // DefaultTextStyle instead of Flutter's debug fallback style (yellow
    // underlines / mismatched metrics).
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Material(
        type: MaterialType.transparency,
        child: GlassIsolationScope(
          isolated: true,
          defaultQuality: indicatorQuality,
          child: GlassTabBar.bottom(
            tabs: [
              for (final item in items)
                GlassTab(
                  icon: Icon(item.icon),
                  activeIcon: Icon(item.selectedIcon),
                  label: item.label,
                  semanticsIdentifier: item.label,
                ),
            ],
            selectedIndex: selectedIndex,
            onTabSelected: (index) {
              // When the popover destination is active no direct tab is selected,
              // so tapping either direct tab (including Calc index 0) must navigate.
              if (popoverSelectedIndex == null && index == selectedIndex) {
                return;
              }
              AppHaptics.tap(context, strength: AppHapticStrength.selection);
              onSelected(index);
            },
            extraButton: popoverItems.isEmpty
                ? null
                : GlassTabBarExtraButton.menu(
                    icon: Icon(
                      popoverSelectedIndex != null
                          ? popoverSelectedIcon
                          : popoverIcon,
                    ),
                    label: popoverLabel,
                    selected: popoverSelectedIndex != null,
                    size: design.tabBarHeight,
                    placement: GlassExtraButtonPlacement.right,
                    menuWidth: 238,
                    menuItems: [
                      for (var i = 0; i < popoverItems.length; i++)
                        () {
                          final item = popoverItems[i];
                          final isSelected = popoverSelectedIndex == i;
                          return GlassMenuItem(
                            title: item.label,
                            icon: Icon(
                              isSelected ? item.selectedIcon : item.icon,
                              size: 20,
                              color: isSelected
                                  ? primary
                                  : onSurfaceVariant.withValues(alpha: 0.85),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: primary,
                                  )
                                : null,
                            semanticsSelected: isSelected,
                            onTap: () {
                              AppHaptics.tap(
                                context,
                                strength: AppHapticStrength.selection,
                              );
                              onPopoverSelected?.call(i);
                            },
                          );
                        }(),
                    ],
                  ),
            barHeight: design.tabBarHeight,
            horizontalPadding: design.tabBarHorizontalPadding,
            verticalPadding: design.tabBarVerticalPadding,
            barBorderRadius: GlassDefaults.capsuleRadius,
            iconSize: design.tabBarIconSize,
            selectedIconColor: primary,
            unselectedIconColor: onSurfaceVariant.withValues(alpha: 0.65),
            selectedLabelColor: primary,
            unselectedLabelColor: onSurfaceVariant.withValues(alpha: 0.65),
            selectedLabelStyle: CosmicTypography.inter.copyWith(
              fontSize: design.tabBarSelectedFontSize,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: CosmicTypography.inter.copyWith(
              fontSize: design.tabBarSelectedFontSize,
              fontWeight: FontWeight.w600,
            ),
            indicatorColor: primary.withValues(
              alpha: design.tabBarIndicatorOpacity,
            ),
            quality: indicatorQuality,
            // Static track stays on the single-pass shader; the moving indicator
            // is capped to the performance policy (standard by default) and the
            // adaptive effective tier on constrained devices.
            backgroundQuality: backgroundQuality,
            // Masked dual-layer clipping keeps selected/unselected icons cleanly
            // separated with no duplicate glyphs. At rest no saveLayer is used;
            // indicator shader quality stays capped for smooth tab switching.
            maskingQuality: MaskingQuality.high,
            indicatorJelly: IndicatorJellyPhysics.disabled,
            indicatorLens: IndicatorLensOptics.disabled,
            magnification: 1.0,
            interactionBehavior: reduceMotion
                ? GlassInteractionBehavior.none
                : GlassInteractionBehavior.scaleOnly,
            pressScale: reduceMotion ? 1.0 : 1.02,
            glowDuration: design.motion.fast,
            enableBlend: true,
            groupBackdrop: true,
            adaptiveBrightness: false,
          ),
        ),
      ),
    );
  }
}

/// Zero-shader fallback used for battery saver / reduce transparency.
class _SolidTransparentNav extends StatelessWidget {
  const _SolidTransparentNav({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.popoverItems,
    required this.popoverSelectedIndex,
    required this.onPopoverSelected,
    required this.popoverLabel,
    required this.popoverIcon,
    required this.popoverSelectedIcon,
    required this.height,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<AppNavItem> popoverItems;
  final int? popoverSelectedIndex;
  final ValueChanged<int>? onPopoverSelected;
  final String popoverLabel;
  final IconData popoverIcon;
  final IconData popoverSelectedIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = context.isReduceMotionEnabled;
    final primary = colorScheme.primary;
    final unselected = colorScheme.onSurfaceVariant.withValues(
      alpha: isDark ? 0.72 : 0.68,
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Main navigation',
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 4),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _SolidNavTab(
                    item: items[i],
                    selected: i == selectedIndex,
                    primary: primary,
                    unselected: unselected,
                    isDark: isDark,
                    reduceMotion: reduceMotion,
                    onTap: () {
                      if (i == selectedIndex) return;
                      AppHaptics.tap(
                        context,
                        strength: AppHapticStrength.selection,
                      );
                      onSelected(i);
                    },
                  ),
                ),
              if (popoverItems.isNotEmpty)
                SizedBox(
                  width: 62,
                  child: _SolidPopoverButton(
                    items: popoverItems,
                    selectedIndex: popoverSelectedIndex,
                    onSelected: onPopoverSelected,
                    label: popoverLabel,
                    icon: popoverSelectedIndex != null
                        ? popoverSelectedIcon
                        : popoverIcon,
                    primary: primary,
                    unselected: unselected,
                    isDark: isDark,
                    reduceMotion: reduceMotion,
                    height: height,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SolidPopoverButton extends StatelessWidget {
  const _SolidPopoverButton({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.label,
    required this.icon,
    required this.primary,
    required this.unselected,
    required this.isDark,
    required this.reduceMotion,
    required this.height,
  });

  final List<AppNavItem> items;
  final int? selectedIndex;
  final ValueChanged<int>? onSelected;
  final String label;
  final IconData icon;
  final Color primary;
  final Color unselected;
  final bool isDark;
  final bool reduceMotion;
  final double height;

  Future<void> _open(BuildContext context, Offset globalPosition) async {
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlayBox == null) return;
    final local = overlayBox.globalToLocal(globalPosition);
    final width = 228.0;
    final colorScheme = Theme.of(context).colorScheme;
    final selected = selectedIndex;
    final picked = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(
        (local.dx - width / 2).clamp(8.0, overlayBox.size.width - width - 8),
        overlayBox.size.height - height - 128,
        (overlayBox.size.width - local.dx - width / 2).clamp(
          8.0,
          overlayBox.size.width - width - 8,
        ),
        8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      color: colorScheme.surfaceContainerHigh,
      items: [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 48,
            child: Row(
              children: [
                Icon(
                  selected == i ? items[i].selectedIcon : items[i].icon,
                  size: 20,
                  color: selected == i ? primary : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    items[i].label,
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 14,
                      fontWeight: selected == i
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: selected == i ? primary : colorScheme.onSurface,
                    ),
                  ),
                ),
                if (selected == i)
                  Icon(Icons.check_rounded, size: 18, color: primary),
              ],
            ),
          ),
      ],
    );
    if (picked != null && context.mounted) {
      AppHaptics.tap(context, strength: AppHapticStrength.selection);
      onSelected?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedIndex != null;
    final color = isSelected ? primary : unselected;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: Builder(
        builder: (context) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => _open(context, details.globalPosition),
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? primary.withValues(alpha: 0.16)
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.04)),
                border: Border.all(
                  color: color.withValues(alpha: isSelected ? 0.45 : 0.18),
                ),
              ),
              child: Icon(icon, size: 23, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _SolidNavTab extends StatelessWidget {
  const _SolidNavTab({
    required this.item,
    required this.selected,
    required this.primary,
    required this.unselected,
    required this.isDark,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final Color primary;
  final Color unselected;
  final bool isDark;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final color = selected ? primary : unselected;
    final shadows = selected
        ? [
            Shadow(
              color: primary.withValues(alpha: isDark ? 0.55 : 0.30),
              blurRadius: 12,
            ),
          ]
        : [
            Shadow(
              color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.10),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ];

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1.0,
              duration: duration,
              curve: Curves.easeOutCubic,
              child: Icon(
                selected ? item.selectedIcon : item.icon,
                size: 24,
                color: color,
                shadows: shadows,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: Curves.easeOutCubic,
              style: CosmicTypography.inter.copyWith(
                fontSize: selected ? 10.5 : 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.15,
                color: color,
                shadows: shadows,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
