import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';
import 'app_segmented_control.dart';

/// Shared tab bar backed by the package's [GlassSegmentedControl] (or a
/// shader-free solid fallback) with a [TabController] API compatible with the
/// existing FormulaInfoCard implementation.
class AppTabBar extends StatefulWidget {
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
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.controller.index;
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final next = widget.controller.index;
    if (next != _index) {
      setState(() => _index = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final runtime = context.glassRuntime;
    final primary = widget.indicatorColor ?? colorScheme.primary;
    final selectedColor = widget.labelColor ?? primary;

    if (runtime.solidFallback) {
      return AppSegmentedControl<int>(
        segments: [
          for (var i = 0; i < widget.tabs.length; i++)
            AppSegment(value: i, label: widget.tabs[i]),
        ],
        selected: _index,
        onChanged: (index) {
          if (index == _index) return;
          widget.onTap?.call(index);
          widget.controller.animateTo(index);
        },
        expanded: true,
        height: 36,
        borderRadius: 1000,
        dense: false,
        selectedColor: selectedColor,
        selectedBackgroundColor: primary.withValues(alpha: 0.16),
      );
    }

    return GlassSegmentedControl(
      segments: [
        for (final tab in widget.tabs)
          GlassSegment(label: tab, semanticLabel: tab, id: tab),
      ],
      selectedIndex: _index,
      onSegmentSelected: (index) {
        if (index < 0 || index >= widget.tabs.length) return;
        widget.onTap?.call(index);
        widget.controller.animateTo(index);
      },
      height: 36,
      borderRadius: 1000,
      indicatorColor: primary.withValues(alpha: 0.16),
      backgroundColor: colorScheme.surfaceContainerHigh.withValues(alpha: 0.5),
      selectedTextStyle: CosmicTypography.inter.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: selectedColor,
      ),
      unselectedTextStyle: CosmicTypography.inter.copyWith(
        fontSize: 11,
        color: colorScheme.onSurfaceVariant,
      ),
      indicatorJelly: runtime.reduceMotion
          ? IndicatorJellyPhysics.disabled
          : (runtime.performance.enablePremiumLensWarp
                ? IndicatorJellyPhysics.native
                : IndicatorJellyPhysics.disabled),
      indicatorLens:
          runtime.performance.enablePremiumLensWarp && !runtime.reduceMotion
          ? IndicatorLensOptics.segmentedControl
          : IndicatorLensOptics.disabled,
      maskingQuality:
          runtime.performance.enableHighQualityMasking && !runtime.reduceMotion
          ? MaskingQuality.high
          : MaskingQuality.off,
      interactionBehavior: runtime.reduceMotion
          ? GlassInteractionBehavior.none
          : (runtime.performance.enableDynamicLighting
                ? GlassInteractionBehavior.full
                : GlassInteractionBehavior.scaleOnly),
      useOwnLayer: false,
      quality: runtime.controlQuality,
    );
  }
}
