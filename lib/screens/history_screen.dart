import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_surface.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final primary = colorScheme.primary;

    final historyExpressionStyle = CosmicTypography.robotoMono.copyWith(
      color: onSurfaceVariant,
    );
    final historyResultStyle = CosmicTypography.spaceGrotesk.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: primary,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('HISTORY LOG'),
        actions: [
          AppIconButton(
            icon: Icons.delete_outline,
            color: Colors.red,
            tooltip: 'Clear history',
            onPressed: calc.history.isEmpty
                ? null
                : () {
                    showDialog<void>(
                      context: context,
                      builder: (context) =>
                          _buildClearConfirmation(context, calc, theme),
                    );
                  },
          ),
        ],
      ),
      body: calc.history.isEmpty
          ? const AppEmptyState(icon: Icons.history, title: 'No history yet')
          : ListView.separated(
              padding: context.tokens.screenPadding,
              itemCount: calc.history.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final entry = calc.history[index];
                final separatorIndex = entry.lastIndexOf(' = ');
                final expression = separatorIndex >= 0
                    ? entry.substring(0, separatorIndex)
                    : entry;
                final result = separatorIndex >= 0
                    ? entry.substring(separatorIndex + 3)
                    : '';
                return AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  borderRadius: BorderRadius.circular(
                    context.tokens.radiusMedium,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(expression, style: historyExpressionStyle),
                      if (result.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(result, style: historyResultStyle),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildClearConfirmation(
    BuildContext context,
    CalculatorProvider calc,
    ThemeData theme,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final titleStyle = CosmicTypography.spaceGrotesk.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: isDark ? Colors.white : Colors.black,
    );
    final bodyStyle = CosmicTypography.inter.copyWith(
      fontSize: 14,
      color: isDark ? Colors.white70 : Colors.black87,
    );

    return AppDialogSurface(
      blurSigma: 20,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.delete_sweep, color: Colors.red, size: 32),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Clear History?', style: titleStyle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This action cannot be undone and all calculation logs will be lost.',
            textAlign: TextAlign.center,
            style: bodyStyle,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'CANCEL',
                  variant: AppButtonVariant.ghost,
                  foregroundColor: isDark ? Colors.white54 : Colors.black54,
                  textStyle: CosmicTypography.inter.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: AppButton(
                  label: 'CLEAR ALL',
                  variant: AppButtonVariant.prominent,
                  textStyle: CosmicTypography.inter.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    calc.clearHistory();
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
