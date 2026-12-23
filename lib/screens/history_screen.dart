import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_dialog.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_surface.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    return AppScaffold(
      title: 'HISTORY LOG',
      actions: [
        AppIconButton(
          icon: Icons.delete_outline,
          color: Colors.red,
          tooltip: 'Clear history',
          onPressed: calc.history.isEmpty
              ? null
              : () => _confirmClear(context, calc),
        ),
      ],
      body: const _HistoryBody(),
    );
  }
}

/// Content used inside the morphing [GlassModalSheet] opened from the
/// calculator screen.
class HistorySheet extends StatelessWidget {
  const HistorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    return InheritedGlassSurfaceStyle(
      surfaceStyle: GlassSurfaceStyle.solid,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 12, 8),
              child: Row(
                children: [
                  Text(
                    'HISTORY LOG',
                    style: CosmicTypography.spaceGrotesk.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  AppIconButton(
                    icon: Icons.delete_outline,
                    color: Colors.red,
                    tooltip: 'Clear history',
                    onPressed: calc.history.isEmpty
                        ? null
                        : () => _confirmClear(context, calc),
                  ),
                ],
              ),
            ),
            const Expanded(child: _HistoryBody()),
          ],
        ),
      ),
    );
  }
}

class _HistoryBody extends StatelessWidget {
  const _HistoryBody();

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final colorScheme = Theme.of(context).colorScheme;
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

    if (calc.history.isEmpty) {
      return const AppEmptyState(icon: Icons.history, title: 'No history yet');
    }

    return ListView.separated(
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
          borderRadius: BorderRadius.circular(context.tokens.radiusMedium),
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
    );
  }
}

void _confirmClear(BuildContext context, CalculatorProvider calc) {
  AppDialog.show<void>(
    context: context,
    title: 'Clear History?',
    message:
        'This action cannot be undone and all calculation logs will be lost.',
    actions: [
      AppDialogAction(
        label: 'CANCEL',
        onPressed: () => Navigator.of(context).pop(),
      ),
      AppDialogAction(
        label: 'CLEAR ALL',
        isPrimary: true,
        isDestructive: true,
        onPressed: () {
          calc.clearHistory();
          Navigator.of(context).pop();
        },
      ),
    ],
  );
}
