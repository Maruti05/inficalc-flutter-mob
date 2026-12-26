import 'package:material_ui/material_ui.dart';

import '../core/glass/glass_runtime.dart';
import '../services/app_haptics.dart';
import '../widgets/common/app_segmented_control.dart';
import 'calculator_button.dart';

class KeypadSection extends StatefulWidget {
  final bool isScientific;
  const KeypadSection({super.key, required this.isScientific});

  @override
  State<KeypadSection> createState() => _KeypadSectionState();
}

class _KeypadSectionState extends State<KeypadSection> {
  String _currentCategory = 'TRIG';

  // Compact category names for chips
  static const List<String> _categories = ['TRIG', 'ALGEBRA', 'CONST', 'STATS'];

  // Category → function buttons (adjusted to make room for big AC/C)
  static const Map<String, List<List<String>>> _categoryButtons = {
    'TRIG': [
      ['sin', 'cos', 'tan', 'AC'],
      ['asin', 'acos', 'atan', 'C'],
    ],
    'ALGEBRA': [
      ['x²', 'xⁿ', '√', 'AC'],
      ['log', 'ln', 'abs', 'C'],
    ],
    'CONST': [
      ['π', 'e', 'φ', 'AC'],
      ['√2', 'ln2', 'log2e', 'C'],
    ],
    'STATS': [
      ['sin', 'cos', 'log', 'AC'],
      ['x²', '√', 'abs', 'C'],
    ],
  };

  // Category icons
  static const Map<String, IconData> _categoryIcons = {
    'TRIG': Icons.change_history_rounded,
    'ALGEBRA': Icons.functions_rounded,
    'CONST': Icons.all_inclusive_rounded,
    'STATS': Icons.bar_chart_rounded,
  };

  // Pre-defined keypad rows (avoid re-creating literals on every build).
  static const List<String> _scientificRow1 = ['7', '8', '9', '/', '%'];
  static const List<String> _scientificRow2 = ['4', '5', '6', 'x', '-'];
  static const List<String> _scientificRow3 = ['1', '2', '3', '+/-', '+'];
  static const List<String> _scientificRow4 = ['0', '00', '.', '='];
  static const List<String> _standardRow1 = ['AC', 'C', '%', '/'];
  static const List<String> _standardRow2 = ['7', '8', '9', 'x'];
  static const List<String> _standardRow3 = ['4', '5', '6', '-'];
  static const List<String> _standardRow4 = ['1', '2', '3', '+'];
  static const List<String> _standardRow5 = ['0', '00', '.', '='];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.isReduceMotionEnabled;
    final switchDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 500);

    return TweenAnimationBuilder<double>(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
      tween: Tween<double>(end: widget.isScientific ? 5 : 3),
      builder: (context, flexValue, child) {
        return Expanded(flex: (flexValue * 10).toInt(), child: child!);
      },
      child: RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return SizeTransition(
                    sizeFactor: animation,
                    axis: Axis.vertical,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: widget.isScientific
                    ? Padding(
                        key: const ValueKey('selector'),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildCategorySelector(),
                      )
                    : const SizedBox.shrink(key: ValueKey('none')),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: switchDuration,
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    if (reduceMotion) return child;
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.92,
                          end: 1.0,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: widget.isScientific
                      ? _buildScientificKeypad(
                          reduceMotion,
                          key: const ValueKey('scientific'),
                        )
                      : _buildStandardKeypad(key: const ValueKey('standard')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return AppSegmentedControl<String>(
      layout: AppSegmentedLayout.tile,
      expanded: true,
      height: 50,
      spacing: 8,
      segments: [
        for (final cat in _categories)
          AppSegment(value: cat, label: cat, icon: _categoryIcons[cat]!),
      ],
      selected: _currentCategory,
      onChanged: (cat) {
        AppHaptics.tap(context, strength: AppHapticStrength.selection);
        if (_currentCategory != cat) {
          setState(() => _currentCategory = cat);
        }
      },
    );
  }

  Widget _buildScientificKeypad(bool reduceMotion, {Key? key}) {
    final rows = _categoryButtons[_currentCategory]!;
    return Column(
      key: key,
      children: [
        // Category-specific function rows (animated swap)
        SizedBox(
          height: 90,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutQuart,
            switchOutCurve: Curves.easeInQuart,
            transitionBuilder: (child, animation) {
              if (reduceMotion) return child;
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Column(
              key: ValueKey(_currentCategory),
              children: [
                Expanded(child: _buildRow(rows[0], isScientific: true)),
                const SizedBox(height: 3),
                Expanded(child: _buildRow(rows[1], isScientific: true)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 3),
        // Number pad + operators (always visible)
        Expanded(
          child: Column(
            children: [
              Expanded(child: _buildRow(_scientificRow1, isScientific: true)),
              const SizedBox(height: 3),
              Expanded(child: _buildRow(_scientificRow2, isScientific: true)),
              const SizedBox(height: 3),
              Expanded(child: _buildRow(_scientificRow3, isScientific: true)),
              const SizedBox(height: 3),
              Expanded(child: _buildRow(_scientificRow4, isScientific: true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStandardKeypad({Key? key}) {
    return Column(
      key: key,
      children: [
        Expanded(child: _buildRow(_standardRow1)),
        const SizedBox(height: 3),
        Expanded(child: _buildRow(_standardRow2)),
        const SizedBox(height: 3),
        Expanded(child: _buildRow(_standardRow3)),
        const SizedBox(height: 3),
        Expanded(child: _buildRow(_standardRow4)),
        const SizedBox(height: 3),
        Expanded(child: _buildRow(_standardRow5)),
      ],
    );
  }

  Widget _buildRow(List<String> labels, {bool isScientific = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final label in labels)
          Expanded(
            flex: _flexFor(label, labels, isScientific: isScientific),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: CalculatorButton(label: label, isScientific: isScientific),
            ),
          ),
      ],
    );
  }

  static int _flexFor(
    String label,
    List<String> labels, {
    required bool isScientific,
  }) {
    var flex = 1.0;
    if (isScientific) {
      // In scientific mode (5 column baseline)
      if (label == 'AC' || label == 'C' || label == '=') {
        flex = 2.0;
      }
    } else {
      // In standard mode (4 column baseline)
      if (label == 'AC' || label == 'C') {
        flex = 1.25;
      } else if (label == '%' || label == '/') {
        flex = 0.75;
      } else if (label == '=') {
        flex = 2.0;
      } else if (labels.contains('=') && labels.length == 4) {
        // Adjust other buttons in the row containing '=' to keep total flex = 4
        flex = 0.66;
      }
    }
    return (flex * 100).toInt();
  }
}
