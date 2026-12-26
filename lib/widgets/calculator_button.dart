import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/glass/glass_runtime.dart';
import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_haptics.dart';

enum _ButtonKind {
  action,
  clearEntry,
  equals,
  operator,
  function,
  constant,
  number,
  other,
}

class CalculatorButton extends StatelessWidget {
  final String label;
  final bool isScientific;

  const CalculatorButton({
    super.key,
    required this.label,
    this.isScientific = false,
  });

  static const Set<String> _operatorLabels = {'+', '-', 'x', '/', '%'};
  static const Set<String> _functionLabels = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'log',
    'ln',
    '√',
    'abs',
    'x²',
    'xⁿ',
    'n!',
  };
  static const Set<String> _constantLabels = {
    'π',
    'e',
    'φ',
    '√2',
    'ln2',
    'log2e',
  };
  static final RegExp _numberPattern = RegExp(r'^[0-9.]+$');

  static _ButtonKind _classify(String label) {
    if (label == 'AC') return _ButtonKind.action;
    if (label == 'C') return _ButtonKind.clearEntry;
    if (label == '=') return _ButtonKind.equals;
    if (_operatorLabels.contains(label)) return _ButtonKind.operator;
    if (_functionLabels.contains(label)) return _ButtonKind.function;
    if (_constantLabels.contains(label)) return _ButtonKind.constant;
    if (_numberPattern.hasMatch(label)) return _ButtonKind.number;
    return _ButtonKind.other;
  }

  void _onTap(BuildContext context) {
    final theme = context.read<ThemeProvider>();
    AppHaptics.tap(context);

    final calc = context.read<CalculatorProvider>();
    if (label == 'AC') {
      calc.clear();
    } else if (label == 'C') {
      calc.delete();
    } else if (label == '=') {
      calc.calculate(theme.decimalPrecision);
    } else {
      calc.append(label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final runtime = context.glassRuntime;
    final kind = _classify(label);

    const Color acRed = Color(0xFFC62828);
    const Color operatorTeal = Color(0xFF26A69A);
    const Color equalsBlue = Color(0xFF42A5F5);
    const Color funcPurple = Color(0xFF7E57C2);

    final GlassButtonStyle style;
    final Color? tint;
    final Color textColor;

    switch (kind) {
      case _ButtonKind.action:
        style = GlassButtonStyle.prominent;
        tint = acRed;
        textColor = Colors.white;
      case _ButtonKind.clearEntry:
        style = GlassButtonStyle.filled;
        tint = acRed;
        textColor = acRed;
      case _ButtonKind.equals:
        style = GlassButtonStyle.prominent;
        tint = equalsBlue;
        textColor = Colors.white;
      case _ButtonKind.operator:
        style = GlassButtonStyle.filled;
        tint = operatorTeal;
        textColor = operatorTeal;
      case _ButtonKind.function:
        style = GlassButtonStyle.filled;
        tint = funcPurple;
        textColor = funcPurple;
      case _ButtonKind.constant:
        style = GlassButtonStyle.filled;
        tint = equalsBlue;
        textColor = equalsBlue;
      case _ButtonKind.number:
        style = GlassButtonStyle.filled;
        tint = null;
        textColor = colorScheme.onSurface;
      case _ButtonKind.other:
        style = GlassButtonStyle.clear;
        tint = null;
        textColor = colorScheme.onSurface;
    }

    var fontSize = isScientific ? 14.0 : 22.0;
    if (MediaQuery.sizeOf(context).width < 360) fontSize -= 2;
    if (label == 'log2e' ||
        label == 'asin' ||
        label == 'acos' ||
        label == 'atan') {
      fontSize = 12;
    }

    // Keys are opaque fills, like the native iOS calculator. Twenty glass
    // backdrop samples per frame were the main raster cost on Android GLES;
    // the display and tab bar keep true glass.
    final Color fill = switch (kind) {
      _ButtonKind.action || _ButtonKind.equals => tint!,
      _ =>
        tint == null
            ? colorScheme.surfaceContainerHigh
            : Color.alphaBlend(
                tint.withValues(alpha: 0.18),
                colorScheme.surfaceContainerHigh,
              ),
    };

    return GlassButton.custom(
      onTap: () => _onTap(context),
      style: style,
      surfaceStyle: GlassSurfaceStyle.solid,
      tintColor: tint,
      color: fill,
      shape: const LiquidRoundedSuperellipse(borderRadius: 16),
      width: double.infinity,
      height: double.infinity,
      label: label,
      interactionScale: runtime.reduceMotion ? 1.0 : 1.04,
      child: Center(
        child: Text(
          label,
          style: CosmicTypography.spaceGrotesk.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
