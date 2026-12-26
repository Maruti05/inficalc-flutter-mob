import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../data/formulas.dart';
import 'common/app_button.dart';
import 'common/app_segmented_control.dart';
import 'common/app_surface.dart';

/// Formula "guide" card with three content tabs: About, Variables and History.
///
/// The card is *content-driven*: it has no fixed height, so it grows to fit
/// whichever tab is open and the surrounding page scroll view handles the
/// overflow. Tabs are a full-width segmented control (liquid glass with a solid
/// fallback) and every variable row can be tapped to copy its symbol.
class FormulaInfoCard extends StatefulWidget {
  final FormulaInfo info;
  final Color primaryColor;

  /// Equation (e.g. `V = I × R`) shown on the History tab. Optional so the
  /// card can still be used with [FormulaInfo] alone.
  final String? equation;

  /// Display name used in copy feedback. Defaults to "this formula".
  final String? title;

  const FormulaInfoCard({
    super.key,
    required this.info,
    required this.primaryColor,
    this.equation,
    this.title,
  });

  @override
  State<FormulaInfoCard> createState() => _FormulaInfoCardState();
}

class _FormulaInfoCardState extends State<FormulaInfoCard> {
  static const List<String> _tabs = <String>[
    'ABOUT',
    'VARIABLES',
    'HISTORY',
  ];

  int _index = 0;

  /// Index of the variable whose copy just happened (shows a check mark).
  int? _copiedIndex;

  @override
  void didUpdateWidget(covariant FormulaInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.info, widget.info)) {
      setState(() {
        _index = 0;
        _copiedIndex = null;
      });
    }
  }

  void _selectTab(int index) {
    if (index < 0 || index >= _tabs.length || index == _index) return;
    setState(() => _index = index);
  }

  String get _displayName => widget.title ?? 'this formula';

  void _copy(String text, String message) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }).catchError((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Could not access the clipboard.'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
    });
  }

  void _copyVariable(int index, FormulaVariable variable) {
    setState(() => _copiedIndex = index);
    _copy(variable.symbol, 'Copied "${variable.symbol}" from $_displayName');
  }

  void _copyAll(List<FormulaVariable> variables) {
    if (variables.isEmpty) return;
    final buffer = StringBuffer();
    for (final variable in variables) {
      if (buffer.isNotEmpty) buffer.write('\n');
      buffer.write(_variableLine(variable));
    }
    _copy(
      buffer.toString(),
      'Copied ${variables.length} variable'
      '${variables.length == 1 ? '' : 's'} from $_displayName',
    );
  }

  void _copyEquation(String equation) {
    _copy(equation, 'Copied formula from $_displayName');
  }

  String _variableLine(FormulaVariable variable) {
    final name = variable.name.isEmpty ? '' : ' = ${variable.name}';
    final unit = variable.unit.isEmpty ? '' : ' (${variable.unit})';
    return '${variable.symbol}$name$unit';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = widget.primaryColor;
    final isDark = theme.brightness == Brightness.dark;
    final variables = widget.info.variables;

    return AppCard(
      margin: const EdgeInsets.only(top: AppSpacing.xxl),
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(24),
      color: colorScheme.surfaceContainerLow,
      border: Border.all(color: primary.withValues(alpha: 0.2), width: 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(colorScheme.onSurfaceVariant, variables.length),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: AppSegmentedControl<int>(
              segments: [
                for (var index = 0; index < _tabs.length; index++)
                  AppSegment(value: index, label: _tabs[index]),
              ],
              selected: _index,
              onChanged: _selectTab,
              expanded: true,
              height: 38,
              borderRadius: 999,
              dense: false,
              selectedColor: primary,
              selectedBackgroundColor: primary.withValues(alpha: 0.16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: IndexedStack(
              index: _index,
              children: [
                _buildAboutTab(primary, isDark),
                _buildVariablesTab(primary, isDark, variables),
                _HistoryTab(
                  info: widget.info,
                  primary: primary,
                  isDark: isDark,
                  equation: widget.equation,
                  onCopyEquation: _copyEquation,
                  copyAllVariables: _copyAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------

  Widget _buildHeader(Color onSurfaceVariant, int variableCount) {
    final primary = widget.primaryColor;
    final subtitle = variableCount == 0
        ? 'No variable metadata'
        : '$variableCount variable${variableCount == 1 ? '' : 's'} '
            'in this equation';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          AppSurface(
            variant: AppSurfaceVariant.plain,
            width: 44,
            height: 44,
            alignment: Alignment.center,
            borderRadius: BorderRadius.circular(14),
            color: primary.withValues(alpha: 0.16),
            child: Icon(Icons.functions, size: 22, color: primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'FORMULA GUIDE',
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                    color: onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 12,
                    color: onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.info_outline,
            size: 18,
            color: primary.withValues(alpha: 0.65),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------

  Widget _sectionTitle(IconData icon, String label, Color primary) {
    return Row(
      children: [
        Icon(icon, size: 16, color: primary),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: CosmicTypography.inter.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.4,
            color: primary,
          ),
        ),
      ],
    );
  }

  Widget _scrollableContent(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: child,
    );
  }

  // ---------------------------------------------------------------------
  // ABOUT
  // ---------------------------------------------------------------------

  Widget _buildAboutTab(Color primary, bool isDark) {
    final info = widget.info;
    final colorScheme = Theme.of(context).colorScheme;

    return _scrollableContent(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.info_outline, 'Description', primary),
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.description,
            style: CosmicTypography.inter.copyWith(
              fontSize: 14,
              height: 1.5,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _sectionTitle(Icons.lightbulb_outline, 'Real World Uses', primary),
          const SizedBox(height: AppSpacing.xs),
          AppSurface(
            variant: AppSurfaceVariant.plain,
            padding: const EdgeInsets.all(AppSpacing.md),
            borderRadius: BorderRadius.circular(14),
            color: primary.withValues(alpha: 0.08),
            border: Border.all(color: primary.withValues(alpha: 0.18)),
            child: Text(
              info.realWorldUses,
              style: CosmicTypography.inter.copyWith(
                fontSize: 13,
                height: 1.45,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          if (info.history.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(
              Icons.auto_stories_outlined,
              'Origin & Discovery',
              primary,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              info.history,
              style: CosmicTypography.inter.copyWith(
                fontSize: 13,
                height: 1.5,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
          if (info.variables.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                'No variable details are available for this equation yet.',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // VARIABLES
  // ---------------------------------------------------------------------

  Widget _buildVariablesTab(
    Color primary,
    bool isDark,
    List<FormulaVariable> variables,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final chipBackground = colorScheme.surfaceContainerHighest;

    if (variables.isEmpty) {
      return _scrollableContent(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Column(
            children: [
              Icon(
                Icons.data_object_rounded,
                size: 36,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No variables listed',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'This equation does not have variable metadata yet.',
                textAlign: TextAlign.center,
                style: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _scrollableContent(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tap a row to copy its symbol. '
                  '"Copy all" grabs every entry at once.',
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                  ),
                ),
              ),
              AppButton(
                label: 'COPY ALL',
                size: AppButtonSize.small,
                variant: AppButtonVariant.outline,
                onPressed: () => _copyAll(variables),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var index = 0; index < variables.length; index++)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == variables.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: _VariableRow(
                variable: variables[index],
                primary: primary,
                isDark: isDark,
                chipBackground: chipBackground,
                copied: _copiedIndex == index,
                onTap: () => _copyVariable(index, variables[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _VariableRow extends StatelessWidget {
  const _VariableRow({
    required this.variable,
    required this.primary,
    required this.isDark,
    required this.chipBackground,
    required this.copied,
    required this.onTap,
  });

  final FormulaVariable variable;
  final Color primary;
  final bool isDark;
  final Color chipBackground;
  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      label: 'Copy ${variable.symbol}, ${variable.name}, '
          'unit ${variable.unit.isEmpty ? "dimensionless" : variable.unit}',
      child: AppSurface(
        variant: AppSurfaceVariant.plain,
        padding: const EdgeInsets.all(AppSpacing.sm),
        borderRadius: BorderRadius.circular(14),
        color: chipBackground,
        border: Border.all(color: primary.withValues(alpha: 0.16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSurface(
                  variant: AppSurfaceVariant.plain,
                  width: 52,
                  height: 48,
                  alignment: Alignment.center,
                  borderRadius: BorderRadius.circular(10),
                  color: primary.withValues(alpha: 0.14),
                  child: Text(
                    variable.symbol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CosmicTypography.spaceGrotesk.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        variable.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: CosmicTypography.inter.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        variable.unit.isEmpty
                            ? 'Dimensionless'
                            : 'Unit: ${variable.unit}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CosmicTypography.robotoMono.copyWith(
                          fontSize: 11,
                          color: onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  copied ? Icons.check_circle : Icons.copy_outlined,
                  size: 20,
                  color: copied
                      ? primary
                      : onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------------
// HISTORY
// -------------------------------------------------------------------------

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.info,
    required this.primary,
    required this.isDark,
    required this.equation,
    required this.onCopyEquation,
    required this.copyAllVariables,
  });

  final FormulaInfo info;
  final Color primary;
  final bool isDark;
  final String? equation;
  final ValueChanged<String> onCopyEquation;
  final ValueChanged<List<FormulaVariable>> copyAllVariables;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_edu, size: 16, color: primary),
              const SizedBox(width: 6),
              Text(
                'ORIGIN & DISCOVERY',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                  color: primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppSurface(
            variant: AppSurfaceVariant.plain,
            padding: const EdgeInsets.all(AppSpacing.lg),
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                primary.withValues(alpha: 0.12),
                primary.withValues(alpha: 0.04),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: primary.withValues(alpha: 0.22)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_stories,
                    size: 20,
                    color: primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    info.history.trim().isEmpty
                        ? 'No history is recorded for this equation yet. '
                            'Check the About tab for a description and '
                            'real-world uses, or add history to the formula '
                            'in the data.'
                        : info.history,
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 13,
                      height: 1.5,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (equation != null && equation!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'FORMULA AT A GLANCE',
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.4,
                      color: primary,
                    ),
                  ),
                ),
                AppButton(
                  label: 'COPY',
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.outline,
                  onPressed: () => onCopyEquation(equation!),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primary.withValues(alpha: 0.16)),
              ),
              child: SelectableText(
                equation!,
                style: CosmicTypography.robotoMono.copyWith(
                  fontSize: 13,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
          if (info.variables.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'WHAT EACH TERM MEANS',
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.4,
                      color: primary,
                    ),
                  ),
                ),
                AppButton(
                  label: 'COPY ALL',
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.outline,
                  onPressed: () => copyAllVariables(info.variables),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final variable in info.variables)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _HistoryVariableRow(
                  variable: variable,
                  primary: primary,
                  isDark: isDark,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Icon(Icons.tips_and_updates_outlined, size: 16, color: primary),
              const SizedBox(width: 6),
              Text(
                'USING IT',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                  color: primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _tip(
            'Enter values in the units shown for each input. '
            'Mixing units (e.g. grams with kilograms) is the most common '
            'source of wrong results.',
            primary,
            isDark,
          ),
          _tip(
            'Open the VARIABLES tab to see every symbol and unit before you '
            'calculate, and copy symbols to reuse them.',
            primary,
            isDark,
          ),
          _tip(
            'If the result is an error, the message names the offending input '
            '(for example a zero denominator). Fix that value and calculate '
            'again.',
            primary,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _tip(String text, Color primary, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 6, color: primary.withValues(alpha: 0.7)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: CosmicTypography.inter.copyWith(
                fontSize: 12.5,
                height: 1.45,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------------
// HISTORY variable row (inline copy of each variable)
// -------------------------------------------------------------------------

class _HistoryVariableRow extends StatelessWidget {
  const _HistoryVariableRow({
    required this.variable,
    required this.primary,
    required this.isDark,
  });

  final FormulaVariable variable;
  final Color primary;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return AppSurface(
      variant: AppSurfaceVariant.plain,
      padding: const EdgeInsets.all(AppSpacing.md),
      borderRadius: BorderRadius.circular(14),
      color: colorScheme.surfaceContainerHighest,
      border: Border.all(color: primary.withValues(alpha: 0.14)),
      child: Row(
        children: [
          AppSurface(
            variant: AppSurfaceVariant.plain,
            width: 44,
            height: 44,
            alignment: Alignment.center,
            borderRadius: BorderRadius.circular(10),
            color: primary.withValues(alpha: 0.12),
            child: Text(
              variable.symbol,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CosmicTypography.spaceGrotesk.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  variable.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  variable.unit.isEmpty
                      ? 'Dimensionless'
                      : 'Unit: ${variable.unit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CosmicTypography.robotoMono.copyWith(
                    fontSize: 11,
                    color: onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.copy_outlined,
            size: 18,
            color: onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}