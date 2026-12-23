import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../providers/converter_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/common/app_surface.dart';

class UnitConverterScreen extends StatelessWidget {
  const UnitConverterScreen({super.key});

  static const Map<String, IconData> _categoryIcons = {
    'LENGTH': Icons.straighten,
    'MASS': Icons.scale,
    'SPEED': Icons.speed,
    'TIME': Icons.access_time,
    'VOLUME': Icons.opacity,
    'TEMPERATURE': Icons.thermostat,
    'AREA': Icons.layers,
    'DATA': Icons.data_usage,
    'PRESSURE': Icons.compress,
    'ENERGY': Icons.bolt,
  };

  @override
  Widget build(BuildContext context) {
    final converter = context.watch<ConverterProvider>();
    // Only rebuild when precision actually changes (not on unrelated settings).
    final precision = context.select((ThemeProvider p) => p.decimalPrecision);
    final tokens = context.tokens;
    final colorScheme = Theme.of(context).colorScheme;

    return AppScaffold(
      title: 'UNIT CONVERTER',
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              // Single native iOS full-width category pull-down. Shows the
              // active category and accommodates all 10 types in a GlassMenu
              // without horizontal scrolling, chips, or vertical overflow.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: AppDropdown<String>(
                  expanded: true,
                  value: converter.currentCategory,
                  items: converter.categories.keys.toList(growable: false),
                  labelOf: (value) => value,
                  iconOf: (value) => _categoryIcons[value] ?? Icons.category,
                  icon: Icon(
                    _categoryIcons[converter.currentCategory] ?? Icons.category,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  buttonHeight: 40,
                  menuWidth: 230,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: colorScheme.onSurface,
                  ),
                  semanticLabel: 'Conversion category',
                  onChanged: converter.updateCategory,
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: (box.maxHeight - 8).clamp(
                                  0.0,
                                  double.infinity,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildConverterDisplay(
                                    context,
                                    converter,
                                    converter.inputVal,
                                    converter.fromUnit,
                                    isInput: true,
                                    precision: precision,
                                  ),

                                  // SWAP ICON
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: AppIconButton(
                                      icon: Icons.swap_vert,
                                      variant: AppIconButtonVariant.tonal,
                                      tooltip: 'Swap units',
                                      minSize: 36,
                                      iconSize: 22,
                                      onPressed: () =>
                                          converter.swapUnits(precision),
                                    ),
                                  ),

                                  _buildConverterDisplay(
                                    context,
                                    converter,
                                    converter.outputVal,
                                    converter.toUnit,
                                    isInput: false,
                                    precision: precision,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Keypad anchored at the bottom; display area scrolls on
                    // compact screens instead of overflowing.
                    _buildConverterKeypad(
                      context,
                      converter,
                      precision,
                      constraints,
                      tokens,
                    ),

                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildConverterDisplay(
    BuildContext context,
    ConverterProvider converter,
    String val,
    String currentUnit, {
    required bool isInput,
    required int precision,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return AppSurface(
      variant: AppSurfaceVariant.card,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: BorderRadius.circular(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Label + native iOS pull-down unit selector
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: Text(
                  isInput ? 'FROM' : 'TO',
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 9,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w800,
                    color: isInput
                        ? primary
                        : onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              AppDropdown<String>(
                value: currentUnit,
                items: converter.categories[converter.currentCategory]!,
                labelOf: (value) => value,
                iconColor: onSurfaceVariant.withValues(alpha: 0.85),
                icon: Icon(
                  Icons.unfold_more_rounded,
                  size: 18,
                  color: isInput ? primary : onSurfaceVariant,
                ),
                style: CosmicTypography.inter.copyWith(
                  fontSize: 13,
                  color: onSurface,
                  fontWeight: FontWeight.w600,
                ),
                buttonHeight: 34,
                menuWidth: 230,
                semanticLabel: isInput ? 'From unit' : 'To unit',
                onChanged: (newValue) {
                  if (isInput) {
                    converter.updateUnits(
                      newValue,
                      converter.toUnit,
                      precision,
                    );
                  } else {
                    converter.updateUnits(
                      converter.fromUnit,
                      newValue,
                      precision,
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            // Value
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                val,
                textAlign: TextAlign.end,
                style: CosmicTypography.spaceGrotesk.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isInput ? onSurface : const Color(0xFF4DB6AC),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConverterKeypad(
    BuildContext context,
    ConverterProvider converter,
    int precision,
    BoxConstraints constraints,
    AppDesignTokens tokens,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: constraints.maxWidth * 0.04),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildKeypadRow(context, const ['7', '8', '9'], converter, precision),
          _buildKeypadRow(context, const ['4', '5', '6'], converter, precision),
          _buildKeypadRow(context, const ['1', '2', '3'], converter, precision),
          Row(
            children: [
              _buildConverterButton(
                context,
                '.',
                () => converter.appendInput('.', precision),
              ),
              _buildConverterButton(
                context,
                '0',
                () => converter.appendInput('0', precision),
              ),
              _buildConverterButton(
                context,
                'DEL',
                () => converter.delete(precision),
                isAccent: true,
                isIcon: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadRow(
    BuildContext context,
    List<String> labels,
    ConverterProvider converter,
    int precision,
  ) {
    return Row(
      children: [
        for (final label in labels)
          _buildConverterButton(
            context,
            label,
            () => converter.appendInput(label, precision),
          ),
      ],
    );
  }

  Widget _buildConverterButton(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    bool isAccent = false,
    bool isIcon = false,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final keypadTextStyle = CosmicTypography.spaceGrotesk.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: isAccent ? Colors.redAccent : onSurface,
    );

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: isIcon && label == 'DEL'
            ? AppButton(
                icon: Icons.backspace_outlined,
                variant: AppButtonVariant.dangerTonal,
                size: AppButtonSize.medium,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(16),
                semanticLabel: 'Delete',
                onPressed: onTap,
              )
            : AppButton(
                label: label,
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.medium,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(16),
                foregroundColor: isAccent ? Colors.redAccent : onSurface,
                textStyle: keypadTextStyle,
                onPressed: onTap,
              ),
      ),
    );
  }
}
