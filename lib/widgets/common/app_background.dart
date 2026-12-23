import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';

/// Static ambient backdrop that gives Liquid Glass something elegant to
/// refract.
///
/// Light and dark variants are calibrated separately (not inverted). The
/// backdrop is intentionally static: a continuously repeating full-screen
/// animation keeps the raster/compositing pipeline busy behind every glass
/// surface. A single cached [RepaintBoundary] keeps this inexpensive.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = colors.primary;
    final secondary = colors.secondary;
    final design = context.glassRuntime.design;
    final glowOpacity = design.backgroundGlowOpacity.clamp(0.0, 1.0);

    final baseColors = isDark
        ? [
            Color.alphaBlend(primary.withValues(alpha: 0.10), colors.surface),
            colors.surface,
            Color.alphaBlend(secondary.withValues(alpha: 0.08), colors.surface),
          ]
        : [
            Color.alphaBlend(primary.withValues(alpha: 0.10), colors.surface),
            colors.surface,
            Color.alphaBlend(secondary.withValues(alpha: 0.12), colors.surface),
          ];

    final glowA =
        (isDark
                ? primary.withValues(alpha: 0.40)
                : primary.withValues(alpha: 0.22))
            .withValues(alpha: (isDark ? 0.40 : 0.22) * glowOpacity);
    final glowB =
        (isDark
                ? secondary.withValues(alpha: 0.30)
                : secondary.withValues(alpha: 0.20))
            .withValues(alpha: (isDark ? 0.30 : 0.20) * glowOpacity);
    final glowC =
        (isDark
                ? const Color(0xFF7B61FF).withValues(alpha: 0.16)
                : const Color(0xFF7FB8FF).withValues(alpha: 0.18))
            .withValues(alpha: (isDark ? 0.16 : 0.18) * glowOpacity);

    final background = RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: baseColors,
              ),
            ),
          ),
          IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Glow(
                  color: glowA,
                  size: 340,
                  alignment: const Alignment(-0.95, -0.85),
                ),
                _Glow(
                  color: glowB,
                  size: 300,
                  alignment: const Alignment(0.9, 0.65),
                ),
                _Glow(
                  color: glowC,
                  size: 260,
                  alignment: const Alignment(0.15, 0.05),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (child == null) return background;
    return Stack(fit: StackFit.expand, children: [background, child!]);
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.color,
    required this.size,
    required this.alignment,
  });

  final Color color;
  final double size;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
