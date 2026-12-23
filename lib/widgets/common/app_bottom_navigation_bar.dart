import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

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

/// Adaptive Material 3 bottom navigation bar wrapper.
///
/// Uses [NavigationBar] (with built-in SafeArea handling for edge-to-edge and
/// gesture/3-button navigation on every Android version) and keeps rendering
/// isolated so a future Liquid Glass shell only needs to change this widget.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.height = 68,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: primary.withValues(alpha: 0.1), width: 0.5),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: primary.withValues(alpha: 0.12),
          height: height,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
            (states) => IconThemeData(
              size: 22,
              color: states.contains(WidgetState.selected)
                  ? primary
                  : onSurfaceVariant.withValues(alpha: 0.55),
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) => states.contains(WidgetState.selected)
                ? CosmicTypography.spaceGrotesk.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  )
                : CosmicTypography.inter.copyWith(
                    fontSize: 10,
                    color: onSurfaceVariant.withValues(alpha: 0.55),
                  ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            if (index != selectedIndex) onSelected(index);
          },
          destinations: [
            for (final item in items)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
                tooltip: item.label,
              ),
          ],
        ),
      ),
    );
  }
}
