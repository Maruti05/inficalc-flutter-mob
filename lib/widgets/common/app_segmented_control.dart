import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

enum AppSegmentedLayout {
  /// Compact text pills (settings tabs, unit toggles).
  compact,

  /// Equal-width tiles with icon above label (category selectors).
  tile,
}

/// Shared segmented control backed by the package's native iOS
/// [GlassSegmentedControl] with jelly indicator physics and lens optics.
///
/// In battery-saver / reduce-transparency mode (Level 4) it renders an opaque
/// Material control with zero shaders so the interaction stays identical.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.layout = AppSegmentedLayout.compact,
    this.scrollable = false,
    this.expanded = false,
    this.height,
    this.borderRadius,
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

  /// Horizontal natural-width scrollable variant (6+ items / iOS 26 tab-like
  /// segmented strip). Uses [GlassSegmentedControl.scrollable] in glass mode.
  final bool scrollable;
  final bool expanded;
  final double? height;
  final double? borderRadius;
  final double spacing;
  final bool dense;
  final Color? selectedColor;
  final Color? selectedBackgroundColor;
  final Color? selectedBorderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final runtime = context.glassRuntime;
    final isTile = layout == AppSegmentedLayout.tile;
    if (segments.isEmpty) return const SizedBox.shrink();
    final selectedIndex = segments
        .indexWhere((s) => s.value == selected)
        .clamp(0, segments.length - 1);
    final accent = selectedColor ?? colorScheme.primary;
    final controlHeight =
        height ?? (scrollable ? 40.0 : (isTile ? 50.0 : (dense ? 30.0 : 34.0)));
    final effectiveRadius =
        borderRadius ?? (isTile ? 14.0 : (scrollable ? 1000.0 : 10.0));
    final performance = runtime.performance;
    final controlQuality = runtime.controlQuality;
    final reduceMotion = context.isReduceMotionEnabled;
    final interaction = reduceMotion
        ? GlassInteractionBehavior.none
        : (performance.enableDynamicLighting
              ? GlassInteractionBehavior.full
              : GlassInteractionBehavior.scaleOnly);
    final masking = performance.enableHighQualityMasking && !reduceMotion
        ? MaskingQuality.high
        : MaskingQuality.off;
    final lens = performance.enablePremiumLensWarp && !reduceMotion
        ? IndicatorLensOptics.segmentedControl
        : IndicatorLensOptics.disabled;
    final jelly = performance.enablePremiumLensWarp && !reduceMotion
        ? IndicatorJellyPhysics.native
        : IndicatorJellyPhysics.disabled;

    final selectedTextStyle = CosmicTypography.inter.copyWith(
      fontSize: isTile ? 9 : (scrollable ? 12 : (dense ? 10 : 11)),
      fontWeight: FontWeight.bold,
      color: accent,
    );
    final unselectedTextStyle = CosmicTypography.inter.copyWith(
      fontSize: isTile ? 8.5 : (scrollable ? 12 : (dense ? 10 : 11)),
      fontWeight: FontWeight.w500,
      color: colorScheme.onSurfaceVariant,
    );

    if (runtime.solidFallback) {
      if (scrollable) {
        return _SolidScrollableSegmentedControl<T>(
          segments: segments,
          selected: selected,
          onChanged: onChanged,
          height: controlHeight,
          borderRadius: effectiveRadius,
          selectedFill:
              selectedBackgroundColor ?? accent.withValues(alpha: 0.18),
          unselectedFill: colorScheme.surfaceContainerHighest,
          borderColor: selectedBorderColor ?? colorScheme.outlineVariant,
          selectedTextStyle: selectedTextStyle,
          unselectedTextStyle: unselectedTextStyle,
          iconColor: colorScheme.onSurfaceVariant,
          selectedIconColor: accent,
          reduceMotion: reduceMotion,
        );
      }
      return _SolidSegmentedControl<T>(
        segments: segments,
        selected: selected,
        onChanged: onChanged,
        layout: layout,
        expanded: expanded || isTile,
        height: controlHeight,
        borderRadius: effectiveRadius,
        selectedFill: selectedBackgroundColor ?? accent.withValues(alpha: 0.18),
        unselectedFill: colorScheme.surfaceContainerHighest,
        borderColor: selectedBorderColor ?? colorScheme.outlineVariant,
        selectedTextStyle: selectedTextStyle,
        unselectedTextStyle: unselectedTextStyle,
        iconColor: colorScheme.onSurfaceVariant,
        selectedIconColor: accent,
      );
    }

    if (scrollable) {
      return GlassSegmentedControl.scrollable(
        segments: [
          for (final segment in segments)
            GlassSegment(
              icon: segment.icon != null ? Icon(segment.icon, size: 18) : null,
              label: segment.label,
              semanticLabel: segment.label,
              id: segment.value,
            ),
        ],
        selectedIndex: selectedIndex,
        onSegmentSelected: (index) {
          if (index >= 0 && index < segments.length) {
            onChanged(segments[index].value);
          }
        },
        height: controlHeight,
        borderRadius: effectiveRadius,
        padding: const EdgeInsets.all(2),
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        iconSize: 18,
        selectedTextStyle: selectedTextStyle,
        unselectedTextStyle: unselectedTextStyle,
        selectedIconColor: accent,
        unselectedIconColor: colorScheme.onSurfaceVariant,
        indicatorColor:
            selectedBackgroundColor ?? accent.withValues(alpha: 0.18),
        backgroundColor: colorScheme.surfaceContainerHigh.withValues(
          alpha: 0.55,
        ),
        maskingQuality: masking,
        indicatorLens: lens,
        useOwnLayer: false,
        quality: controlQuality,
      );
    }

    Widget control = GlassSegmentedControl(
      segments: [
        for (final segment in segments)
          GlassSegment(
            icon: segment.icon != null
                ? Icon(segment.icon, size: isTile ? 19 : 15)
                : null,
            label: segment.label,
            semanticLabel: segment.label,
            id: segment.value,
          ),
      ],
      selectedIndex: selectedIndex,
      onSegmentSelected: (index) {
        if (index >= 0 && index < segments.length) {
          onChanged(segments[index].value);
        }
      },
      height: controlHeight,
      borderRadius: effectiveRadius,
      padding: const EdgeInsets.all(2),
      selectedTextStyle: selectedTextStyle,
      unselectedTextStyle: unselectedTextStyle,
      indicatorColor: selectedBackgroundColor ?? accent.withValues(alpha: 0.18),
      backgroundColor: colorScheme.surfaceContainerHigh.withValues(alpha: 0.55),
      indicatorJelly: jelly,
      indicatorLens: lens,
      interactionBehavior: interaction,
      maskingQuality: masking,
      useOwnLayer: false,
      quality: controlQuality,
    );

    if (expanded || isTile) {
      control = SizedBox(width: double.infinity, child: control);
    }
    return control;
  }
}

/// Opaque horizontal scrollable segmented control for Level 4 fallback.
class _SolidScrollableSegmentedControl<T> extends StatelessWidget {
  const _SolidScrollableSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    required this.height,
    required this.borderRadius,
    required this.selectedFill,
    required this.unselectedFill,
    required this.borderColor,
    required this.selectedTextStyle,
    required this.unselectedTextStyle,
    required this.iconColor,
    required this.selectedIconColor,
    required this.reduceMotion,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;
  final double borderRadius;
  final Color selectedFill;
  final Color unselectedFill;
  final Color borderColor;
  final TextStyle selectedTextStyle;
  final TextStyle unselectedTextStyle;
  final Color iconColor;
  final Color selectedIconColor;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: unselectedFill,
        borderRadius: radius,
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
      ),
      padding: const EdgeInsets.all(2),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final segment in segments)
              Semantics(
                button: true,
                selected: segment.value == selected,
                label: segment.label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (segment.value != selected) onChanged(segment.value);
                  },
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    height: height - 4,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: segment.value == selected
                          ? selectedFill
                          : Colors.transparent,
                      borderRadius: radius,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (segment.icon != null) ...[
                          Icon(
                            segment.icon,
                            size: 17,
                            color: segment.value == selected
                                ? selectedIconColor
                                : iconColor,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          segment.label,
                          maxLines: 1,
                          style: segment.value == selected
                              ? selectedTextStyle
                              : unselectedTextStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Opaque, shader-free segmented control used by the Level 4 fallback and by
/// [AppTabBar] when solid rendering is active.
class _SolidSegmentedControl<T> extends StatelessWidget {
  const _SolidSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    required this.layout,
    required this.expanded,
    required this.height,
    required this.borderRadius,
    required this.selectedFill,
    required this.unselectedFill,
    required this.borderColor,
    required this.selectedTextStyle,
    required this.unselectedTextStyle,
    required this.iconColor,
    required this.selectedIconColor,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final AppSegmentedLayout layout;
  final bool expanded;
  final double height;
  final double borderRadius;
  final Color selectedFill;
  final Color unselectedFill;
  final Color borderColor;
  final TextStyle selectedTextStyle;
  final TextStyle unselectedTextStyle;
  final Color iconColor;
  final Color selectedIconColor;

  @override
  Widget build(BuildContext context) {
    final isTile = layout == AppSegmentedLayout.tile;
    final radius = BorderRadius.circular(borderRadius);

    final children = <Widget>[];
    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      final isSelected = segment.value == selected;
      final content = isTile && segment.icon != null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  segment.icon,
                  size: 19,
                  color: isSelected ? selectedIconColor : iconColor,
                ),
                const SizedBox(height: 2),
                Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isSelected ? selectedTextStyle : unselectedTextStyle,
                ),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (segment.icon != null) ...[
                  Icon(
                    segment.icon,
                    size: 15,
                    color: isSelected ? selectedIconColor : iconColor,
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: isSelected ? selectedTextStyle : unselectedTextStyle,
                  ),
                ),
              ],
            );

      final cell = Semantics(
        button: true,
        selected: isSelected,
        label: segment.label,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: () {
              if (!isSelected) onChanged(segment.value);
            },
            child: AnimatedContainer(
              duration: context.motionDuration(
                const Duration(milliseconds: 180),
              ),
              curve: Curves.easeOutCubic,
              height: height - 4,
              padding: EdgeInsets.symmetric(horizontal: isTile ? 4 : 8),
              decoration: BoxDecoration(
                color: isSelected ? selectedFill : Colors.transparent,
                borderRadius: radius,
              ),
              child: Center(child: content),
            ),
          ),
        ),
      );
      children.add(expanded ? Expanded(child: cell) : cell);
      if (i != segments.length - 1) children.add(const SizedBox(width: 2));
    }

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: unselectedFill,
        borderRadius: radius,
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
      ),
      padding: const EdgeInsets.all(2),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: children,
      ),
    );
  }
}
