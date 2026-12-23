import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/glass/glass_physics.dart';
import '../core/glass/glass_runtime.dart';
import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../services/app_haptics.dart';
import 'common/app_snack_bar.dart';
import 'common/app_surface.dart';

class DisplaySection extends StatelessWidget {
  const DisplaySection({super.key});

  void _copyToClipboard(BuildContext context, String text) {
    if (text.isEmpty || text == ' ') return;

    unawaited(Clipboard.setData(ClipboardData(text: text)));
    AppHaptics.tap(context, strength: AppHapticStrength.light);

    AppSnackBar.show(
      context,
      'COPIED: $text',
      tone: AppSnackBarTone.primary,
      duration: const Duration(seconds: 2),
      fontSize: 11,
    );
  }

  @override
  Widget build(BuildContext context) {
    final display = context.select(
      (CalculatorProvider calc) => (calc.expression, calc.result),
    );
    final expression = display.$1;
    final result = display.$2;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;

    final expressionStyle = CosmicTypography.robotoMono.copyWith(
      fontSize: 22,
      color: onSurfaceVariant.withValues(alpha: 0.55),
      fontWeight: FontWeight.w500,
    );
    final resultStyle = CosmicTypography.spaceGrotesk.copyWith(
      fontSize: 72,
      height: 1,
      fontWeight: FontWeight.w900,
      color: onSurface,
    );

    return Expanded(
      flex: 30,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: AppSurface(
          variant: AppSurfaceVariant.glass,
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          borderRadius: BorderRadius.circular(28),
          child: Column(
            children: [
              const Spacer(),

              // Expression (Current step)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: () => _copyToClipboard(context, expression),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      expression.isEmpty ? ' ' : expression,
                      style: expressionStyle,
                      maxLines: 1,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Final Result (Big) with spring number transition
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: () => _copyToClipboard(context, result),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RepaintBoundary(
                    child: _SpringResultText(text: result, style: resultStyle),
                  ),
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smooth spring-driven number transition for the calculator result.
class _SpringResultText extends StatefulWidget {
  const _SpringResultText({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<_SpringResultText> createState() => _SpringResultTextState();
}

class _SpringResultTextState extends State<_SpringResultText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void didUpdateWidget(covariant _SpringResultText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    if (context.isReduceMotionEnabled) {
      _controller.value = 1.0;
      return;
    }
    _controller.value = 0.0;
    _controller.animateWith(
      SpringSimulation(
        GlassSprings.display,
        0.0,
        1.0,
        2.4,
        tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(widget.text, style: widget.style, textAlign: TextAlign.end),
      ),
      builder: (context, child) {
        final v = _controller.value;
        final scale = 0.94 + 0.06 * v;
        final opacity = v.clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}
