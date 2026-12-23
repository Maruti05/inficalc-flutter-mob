import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../services/app_haptics.dart';
import '../widgets/common/app_snack_bar.dart';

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
      duration: const Duration(seconds: 1),
      margin: const EdgeInsets.all(20),
      radius: 12,
      fontSize: 11,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Selecting a record keeps equality value-based: the display skips
    // rebuilds for unrelated provider changes (e.g. clearing history).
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
      color: onSurfaceVariant.withValues(alpha: 0.4),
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
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        color: theme.scaffoldBackgroundColor,
        child: Column(
          children: [
            const Spacer(),

            // Expression (Current step)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: () => _copyToClipboard(context, expression),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  expression.isEmpty ? ' ' : expression,
                  style: expressionStyle,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Final Result (Big)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: () => _copyToClipboard(context, result),
              child: Align(
                alignment: Alignment.centerRight,
                child: RepaintBoundary(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      result,
                      style: resultStyle,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
