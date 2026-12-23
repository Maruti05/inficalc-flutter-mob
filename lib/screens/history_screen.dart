import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/calculator_provider.dart';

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
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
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
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: onSurfaceVariant.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: CosmicTypography.inter.copyWith(
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: calc.history.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = calc.history[index];
                final separatorIndex = entry.lastIndexOf(' = ');
                final expression = separatorIndex >= 0
                    ? entry.substring(0, separatorIndex)
                    : entry;
                final result = separatorIndex >= 0
                    ? entry.substring(separatorIndex + 3)
                    : '';
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(expression, style: historyExpressionStyle),
                      if (result.isNotEmpty) ...[
                        const SizedBox(height: 8),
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
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final titleStyle = CosmicTypography.spaceGrotesk.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: isDark ? Colors.white : Colors.black,
    );
    final bodyStyle = CosmicTypography.inter.copyWith(
      fontSize: 14,
      color: isDark ? Colors.white70 : Colors.black87,
    );
    final buttonTextStyle = CosmicTypography.inter.copyWith(
      fontWeight: FontWeight.bold,
      color: Colors.white,
    );

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: onSurfaceVariant.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: onSurfaceVariant.withValues(alpha: 0.05),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_sweep,
                        color: Colors.red,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Clear History?', style: titleStyle),
                    const SizedBox(height: 8),
                    Text(
                      'This action cannot be undone and all calculation logs will be lost.',
                      textAlign: TextAlign.center,
                      style: bodyStyle,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'CANCEL',
                              style: CosmicTypography.inter.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                colors: [
                                  primary,
                                  primary.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                calc.clearHistory();
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text('CLEAR ALL', style: buttonTextStyle),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
