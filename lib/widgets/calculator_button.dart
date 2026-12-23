import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/calculator_provider.dart';
import '../providers/theme_provider.dart';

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

class CalculatorButton extends StatefulWidget {
  final String label;
  final bool isScientific;

  const CalculatorButton({
    super.key,
    required this.label,
    this.isScientific = false,
  });

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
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

  late _ButtonKind _kind;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _kind = _classify(widget.label);
  }

  @override
  void didUpdateWidget(covariant CalculatorButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      _kind = _classify(widget.label);
    }
  }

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

  void _onTapDown(TapDownDetails _) {
    if (!_pressed) {
      setState(() => _pressed = true);
    }
  }

  void _onTapUp(TapUpDetails _) {
    if (_pressed) {
      setState(() => _pressed = false);
    }
  }

  void _onTapCancel() {
    if (_pressed) {
      setState(() => _pressed = false);
    }
  }

  void _onTap() {
    final theme = context.read<ThemeProvider>();
    if (theme.hapticFeedback) {
      switch (theme.hapticIntensity) {
        case HapticIntensity.low:
          HapticFeedback.selectionClick();
        case HapticIntensity.medium:
          HapticFeedback.lightImpact();
        case HapticIntensity.high:
          HapticFeedback.mediumImpact();
      }
    }

    final calc = context.read<CalculatorProvider>();
    final label = widget.label;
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
    final isDark = theme.brightness == Brightness.dark;

    // --- BRANDING COLORS ---
    const Color acRed = Color(0xFFC62828);
    const Color operatorTeal = Color(0xFF26A69A);
    const Color equalsBlue = Color(0xFF42A5F5);
    const Color funcPurple = Color(0xFF7E57C2);

    final Color backgroundColor;
    final Color textColor;

    switch (_kind) {
      case _ButtonKind.action:
        backgroundColor = acRed;
        textColor = Colors.white;
      case _ButtonKind.clearEntry:
        backgroundColor = acRed.withValues(alpha: 0.15);
        textColor = acRed;
      case _ButtonKind.equals:
        backgroundColor = equalsBlue.withValues(alpha: 0.9);
        textColor = Colors.white;
      case _ButtonKind.operator:
        backgroundColor = operatorTeal.withValues(alpha: 0.15);
        textColor = operatorTeal;
      case _ButtonKind.function:
        backgroundColor = funcPurple.withValues(alpha: isDark ? 0.15 : 0.08);
        textColor = funcPurple;
      case _ButtonKind.constant:
        backgroundColor = equalsBlue.withValues(alpha: isDark ? 0.12 : 0.06);
        textColor = equalsBlue;
      case _ButtonKind.number:
        backgroundColor = isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05);
        textColor = colorScheme.onSurface;
      case _ButtonKind.other:
        backgroundColor = isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.03);
        textColor = colorScheme.onSurface;
    }

    var fontSize = widget.isScientific ? 14.0 : 22.0;
    // `sizeOf` only subscribes to size changes, not every MediaQuery change.
    if (MediaQuery.sizeOf(context).width < 360) fontSize -= 2;
    if (widget.label == 'log2e' ||
        widget.label == 'asin' ||
        widget.label == 'acos' ||
        widget.label == 'atan') {
      fontSize = 12;
    }

    final reduceMotion = MediaQuery.reduceMotionOf(context);
    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      boxShadow: _kind == _ButtonKind.equals
          ? [
              BoxShadow(
                color: equalsBlue.withValues(alpha: 0.35),
                blurRadius: 15,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );

    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: _onTap,
        child: Semantics(
          button: true,
          label: widget.label,
          excludeSemantics: true,
          child: AnimatedScale(
            scale: _pressed ? 0.94 : 1.0,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 90),
            curve: Curves.easeOut,
            child: DecoratedBox(
              decoration: decoration,
              child: Center(
                child: Text(
                  widget.label,
                  style: CosmicTypography.spaceGrotesk.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
