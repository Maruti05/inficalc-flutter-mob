import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/formulas.dart';
import '../providers/science_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/formula_info_card.dart';

/// Shared implementation for the Mathematics, Physics and Chemistry tabs.
///
/// The screen is split into small [Selector] widgets so that typing an input
/// only rebuilds the result text, not the whole screen, formula chips or text
/// fields.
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
    final primary = Theme.of(context).colorScheme.primary;
    final precision = context.select((ThemeProvider p) => p.decimalPrecision);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              headerLabel,
              style: CosmicTypography.inter.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: primary,
              ),
            ),
            const SizedBox(height: 12),
            _FormulaSelector(category: category),
            const SizedBox(height: 32),
            _FormulaInputs(precision: precision),
            const SizedBox(height: 32),
            const _ResultCard(),
            const _FormulaInfoSection(),
          ],
        ),
      ),
    );
  }
}

class _FormulaSelector extends StatelessWidget {
  final String category;
  const _FormulaSelector({required this.category});

  @override
  Widget build(BuildContext context) {
    final formulas = context.read<ScienceProvider>().getFormulasByCategory(
      category,
    );
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return SizedBox(
      height: 50,
      child: Selector<ScienceProvider, Formula>(
        selector: (_, science) => science.currentFormula,
        builder: (context, currentFormula, _) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: formulas.length,
            itemBuilder: (context, index) {
              final formula = formulas[index];
              final isSelected = identical(formula, currentFormula);
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  label: Text(formula.title),
                  selected: isSelected,
                  onSelected: (_) {
                    if (!isSelected) {
                      context.read<ScienceProvider>().updateFormula(formula);
                    }
                  },
                  selectedColor: primary.withValues(alpha: 0.2),
                  labelStyle: CosmicTypography.robotoMono.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? primary : onSurfaceVariant,
                  ),
                ),
              );
            },
          );
        },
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
        final colorScheme = Theme.of(context).colorScheme;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
          ),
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
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return Column(
      children: [
        for (var index = 0; index < widget.formula.inputs.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == widget.formula.inputs.length - 1 ? 0 : 20,
            ),
            child: TextField(
              key: ValueKey('${widget.formula.title}_$index'),
              controller: _controllers[index],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              style: CosmicTypography.robotoMono.copyWith(color: onSurface),
              onChanged: (val) => context.read<ScienceProvider>().updateInput(
                index + 1,
                val,
                widget.precision,
              ),
              decoration: InputDecoration(
                labelText: widget.formula.inputs[index],
                labelStyle: CosmicTypography.inter.copyWith(
                  fontSize: 12,
                  color: onSurfaceVariant,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primary, width: 2),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerLow,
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
    final primary = colorScheme.primary;

    return Selector<ScienceProvider, String>(
      selector: (_, science) => science.result,
      builder: (context, result, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary, primary.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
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
              const SizedBox(height: 12),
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
        );
      },
    );
  }
}
