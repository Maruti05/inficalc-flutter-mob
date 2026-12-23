import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../providers/converter_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_choice.dart';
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

    return AppScaffold(
      title: 'UNIT CONVERTER',
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              // Category Selector (Chips)
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  itemCount: converter.categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final cat = converter.categories.keys.elementAt(index);
                    final isSelected = cat == converter.currentCategory;
                    return AppChip(
                      label: cat,
                      icon: _categoryIcons[cat] ?? Icons.category,
                      monospace: false,
                      dense: true,
                      selected: isSelected,
                      onSelected: (_) => converter.updateCategory(cat),
                    );
                  },
                ),
              ),

              Expanded(
                child: Column(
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
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: AppIconButton(
                        icon: Icons.swap_vert,
                        variant: AppIconButtonVariant.tonal,
                        tooltip: 'Swap units',
                        minSize: 36,
                        iconSize: 22,
                        onPressed: () => converter.swapUnits(precision),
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

                    const Spacer(),

                    // Keypad positioned at the bottom
                    _buildConverterKeypad(
                      context,
                      converter,
                      precision,
                      constraints,
                      tokens,
                    ),

                    const SizedBox(height: AppSpacing.xxl),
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
      variant: AppSurfaceVariant.plain,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: BorderRadius.circular(18),
      color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.5),
      border: Border.all(
        color: isInput
            ? primary.withValues(alpha: 0.3)
            : onSurfaceVariant.withValues(alpha: 0.1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Label + Unit Dropdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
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
              AppDropdown<String>(
                value: currentUnit,
                items: converter.categories[converter.currentCategory]!,
                labelOf: (value) => value,
                iconColor: isInput ? primary : onSurfaceVariant,
                style: CosmicTypography.inter.copyWith(
                  fontSize: 13,
                  color: onSurface,
                  fontWeight: FontWeight.w600,
                ),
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
          const Spacer(),
          // Value
          Flexible(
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
                size: AppButtonSize.large,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(16),
                semanticLabel: 'Delete',
                onPressed: onTap,
              )
            : AppButton(
                label: label,
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.large,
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
