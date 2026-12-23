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

/// App-wide transparent, elevated bottom navigation.
///
/// Deliberately renders no background platter, blur layer or selection pill:
/// the bar floats transparently over the ambient app background with lightly
/// shadowed icons/labels, and selection is communicated the iOS way through
/// tint, weight and a subtle scale/glow. This also removes the package tab
/// bar's shader/backdrop-group cost from the most frequently visible screen.
class AppBottomNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.height = 60,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height + 8);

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
                  child: _NavTab(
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
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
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
        : const Duration(milliseconds: 220);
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
