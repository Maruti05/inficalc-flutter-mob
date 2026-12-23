import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';

/// Shared styled tab bar (used by formula info cards and future tabbed pages).
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.indicatorColor,
    this.labelColor,
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final Color? indicatorColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final primary = indicatorColor ?? colorScheme.primary;
    final selectedColor = labelColor ?? primary;

    return TabBar(
      controller: controller,
      onTap: onTap,
      labelColor: selectedColor,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      labelStyle: CosmicTypography.inter.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelStyle: CosmicTypography.inter.copyWith(fontSize: 11),
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(tokens.radiusMedium),
      ),
      dividerColor: Colors.transparent,
      tabs: [for (final tab in tabs) Tab(text: tab)],
    );
  }
}
