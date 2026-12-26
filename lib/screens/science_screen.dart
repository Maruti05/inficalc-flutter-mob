import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../data/formulas.dart';
import '../providers/science_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/app_surface.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/formula_info_card.dart';

/// Shared implementation for the Mathematics, Physics and Chemistry tabs.
///
/// The screen is split into small [Selector] widgets so that typing an input
/// only rebuilds the result text, not the pickers or text fields.
class ScienceScreen extends StatelessWidget {
  final String title;
  final String headerLabel;
  final String category;

  const ScienceScreen({
    super.key,
    required this.title,
    required this.headerLabel,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final precision = context.select((ThemeProvider p) => p.decimalPrecision);

    return AppScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: context.tokens.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(
              headerLabel,
              padding: EdgeInsets.zero,
              uppercase: false,
            ),
            const SizedBox(height: AppSpacing.md),
            _FormulaPicker(category: category),
            const SizedBox(height: AppSpacing.xxxl),
            _FormulaInputs(precision: precision),
            const SizedBox(height: AppSpacing.xxxl),
            const _ResultCard(),
            const _FormulaInfoSection(),
          ],
        ),
      ),
    );
  }
}

/// Two native pull-downs: a topic (subcategory) picker and a formula picker
/// whose rows show the equation in a small monospace line.
class _FormulaPicker extends StatelessWidget {
  final String category;
  const _FormulaPicker({required this.category});

  @override
  Widget build(BuildContext context) {
    final science = context.read<ScienceProvider>();
    final topics = science.getSubcategories(category);
    final tokens = context.tokens;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderRadius: BorderRadius.circular(tokens.radiusXLarge),
      child: Selector<ScienceProvider, Formula>(
        selector: (_, s) => s.currentFormula,
        builder: (context, current, _) {
          final formulas = science.getFormulasBySubcategory(
            category,
            current.subcategory,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PickerLabel('TOPIC'),
              AppDropdown<String>(
                value: current.subcategory,
                items: topics,
                labelOf: (topic) => topic,
                expanded: true,
                semanticLabel: 'Topic',
                onChanged: (topic) {
                  final list = science.getFormulasBySubcategory(
                    category,
                    topic,
                  );
                  if (list.isNotEmpty) science.updateFormula(list.first);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const _PickerLabel('FORMULA'),
              AppDropdown<Formula>(
                value: current,
                items: formulas,
                labelOf: (formula) => formula.name,
                subtitleOf: (formula) => formula.equation,
                expanded: true,
                semanticLabel: 'Formula',
                onChanged: (formula) {
                  if (!identical(formula, current)) {
                    science.updateFormula(formula);
                  }
                },
              ),
              if (current.equation != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  current.equation!,
                  style: CosmicTypography.robotoMono.copyWith(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PickerLabel extends StatelessWidget {
  const _PickerLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        style: CosmicTypography.inter.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _FormulaInputs extends StatelessWidget {
  final int precision;
  const _FormulaInputs({required this.precision});

  @override
  Widget build(BuildContext context) {
    return Selector<ScienceProvider, Formula>(
      selector: (_, science) => science.currentFormula,
      builder: (context, formula, _) {
        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          borderRadius: BorderRadius.circular(context.tokens.radiusXLarge),
          child: _InputFields(
            key: ValueKey(formula),
            formula: formula,
            precision: precision,
          ),
        );
      },
    );
  }
}

class _InputFields extends StatefulWidget {
  final Formula formula;
  final int precision;
  const _InputFields({
    super.key,
    required this.formula,
    required this.precision,
  });

  @override
  State<_InputFields> createState() => _InputFieldsState();
}

class _InputFieldsState extends State<_InputFields> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.formula.inputs.length,
      (_) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.formula.inputs.length;
    return Column(
      children: [
        for (var index = 0; index < count; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == count - 1 ? 0 : AppSpacing.xl,
            ),
            child: AppTextField(
              key: ValueKey('${widget.formula.title}_$index'),
              controller: _controllers[index],
              label: widget.formula.inputs[index],
              monospace: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onChanged: (val) => context.read<ScienceProvider>().updateInput(
                index + 1,
                val,
                widget.precision,
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final primary = colorScheme.primary;

    return Selector<ScienceProvider, String>(
      selector: (_, science) => science.result,
      builder: (context, result, _) {
        // No box shadow: a blurred shadow repaints on every scroll frame.
        return AppSurface(
          variant: AppSurfaceVariant.card,
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          borderRadius: BorderRadius.circular(tokens.radiusXLarge),
          gradient: LinearGradient(
            colors: [primary, primary.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            children: [
              Text(
                'CALCULATED RESULT',
                style: CosmicTypography.inter.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  result,
                  style: CosmicTypography.spaceGrotesk.copyWith(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FormulaInfoSection extends StatelessWidget {
  const _FormulaInfoSection();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Selector<ScienceProvider, Formula>(
      selector: (_, science) => science.currentFormula,
      builder: (context, formula, _) {
        final info = formula.info;
        if (info == null) return const SizedBox.shrink();
        return FormulaInfoCard(
          key: ValueKey(formula),
          info: info,
          primaryColor: primary,
          equation: formula.equation,
          title: formula.name,
        );
      },
    );
  }
}
