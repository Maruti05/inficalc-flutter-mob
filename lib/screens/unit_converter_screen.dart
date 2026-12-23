import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/converter_provider.dart';
import '../providers/theme_provider.dart';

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('UNIT CONVERTER')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              // Category Selector (Chips)
              SizedBox(
                height: 80,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  children: [
                    for (final cat in converter.categories.keys)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ChoiceChip(
                          avatar: Icon(
                            _categoryIcons[cat] ?? Icons.category,
                            size: 16,
                            color: cat == converter.currentCategory
                                ? primary
                                : onSurfaceVariant,
                          ),
                          label: Text(cat),
                          selected: cat == converter.currentCategory,
                          onSelected: (_) => converter.updateCategory(cat),
                          showCheckmark: false,
                          selectedColor: primary.withValues(alpha: 0.15),
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.05),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: cat == converter.currentCategory
                                  ? primary
                                  : onSurfaceVariant.withValues(alpha: 0.15),
                            ),
                          ),
                          labelStyle: CosmicTypography.inter.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: cat == converter.currentCategory
                                ? primary
                                : onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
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
                      child: IconButton(
                        onPressed: () => converter.swapUnits(precision),
                        icon: Icon(Icons.swap_vert, size: 22, color: primary),
                        tooltip: 'Swap units',
                        style: IconButton.styleFrom(
                          backgroundColor: primary.withValues(alpha: 0.1),
                        ),
                        constraints: const BoxConstraints(
                          minHeight: 36,
                          minWidth: 36,
                        ),
                        padding: const EdgeInsets.all(6),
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
                    ),

                    const SizedBox(height: 24),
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

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isInput
              ? primary.withValues(alpha: 0.3)
              : onSurfaceVariant.withValues(alpha: 0.1),
        ),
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
              // UNIT DROPDOWN
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentUnit,
                  isDense: true,
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: isInput ? primary : onSurfaceVariant,
                    size: 18,
                  ),
                  dropdownColor: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 13,
                    color: onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  onChanged: (String? newValue) {
                    if (newValue == null) return;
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
                  items: [
                    for (final value
                        in converter.categories[converter.currentCategory]!)
                      DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      ),
                  ],
                ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: isAccent
                    ? Colors.red.withValues(alpha: 0.1)
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.05)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isAccent
                      ? Colors.red.withValues(alpha: 0.3)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.1)),
                ),
              ),
              alignment: Alignment.center,
              child: isIcon && label == 'DEL'
                  ? const Icon(
                      Icons.backspace_outlined,
                      color: Colors.redAccent,
                      size: 20,
                    )
                  : Text(
                      label,
                      style: CosmicTypography.spaceGrotesk.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isAccent ? Colors.redAccent : onSurface,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
