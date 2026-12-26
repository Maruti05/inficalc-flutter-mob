import 'package:flutter/foundation.dart';

import '../data/formulas.dart';

class ScienceProvider with ChangeNotifier {
  static final RegExp _trailingZerosPattern = RegExp(r'0*$');

  /// Formulas grouped once by category so screens don't re-filter the whole
  /// list on every build/keystroke.
  static final Map<String, List<Formula>> _formulasByCategory = _buildCache();

  static Map<String, List<Formula>> _buildCache() {
    final grouped = <String, List<Formula>>{};
    for (final formula in allFormulas) {
      (grouped[formula.category] ??= []).add(formula);
    }
    return {
      for (final entry in grouped.entries)
        entry.key: List<Formula>.unmodifiable(entry.value),
    };
  }

  /// Category → subcategory → formulas, in declaration order. New formulas
  /// added with a `subcategory` appear automatically.
  static final Map<String, Map<String, List<Formula>>> _bySubcategory =
      _buildSubcategoryCache();

  static Map<String, Map<String, List<Formula>>> _buildSubcategoryCache() {
    final result = <String, Map<String, List<Formula>>>{};
    for (final formula in allFormulas) {
      final subs = result.putIfAbsent(formula.category, () => {});
      (subs[formula.subcategory] ??= []).add(formula);
    }
    return {
      for (final category in result.entries)
        category.key: {
          for (final sub in category.value.entries)
            sub.key: List<Formula>.unmodifiable(sub.value),
        },
    };
  }

  // Current data state
  List<String> _inputs = List.filled(6, '0');
  String _result = '0';

  String get result => _result;

  // Selected formula
  late Formula _currentFormula;
  Formula get currentFormula => _currentFormula;

  ScienceProvider() {
    _currentFormula = allFormulas.first;
  }

  List<Formula> getFormulasByCategory(String category) {
    return _formulasByCategory[category] ?? const <Formula>[];
  }

  List<String> getSubcategories(String category) {
    return List<String>.unmodifiable(
      _bySubcategory[category]?.keys ?? const <String>[],
    );
  }

  List<Formula> getFormulasBySubcategory(String category, String subcategory) {
    return _bySubcategory[category]?[subcategory] ?? const <Formula>[];
  }

  /// Reset state when switching to a different category tab
  void resetForCategory(String category) {
    final categoryFormulas = getFormulasByCategory(category);
    if (categoryFormulas.isNotEmpty) {
      _currentFormula = categoryFormulas.first;
      _inputs = List.filled(6, '0');
      _result = '0';
      notifyListeners();
    }
  }

  void updateFormula(Formula formula) {
    _currentFormula = formula;
    _inputs = List.filled(6, '0');
    _result = '0';
    notifyListeners();
  }

  void updateInput(int field, String val, int precision) {
    // field is 1-indexed
    if (field >= 1 && field <= 6) {
      _inputs[field - 1] = val.isEmpty ? '0' : val;
    }
    _calculate(precision);
  }

  void _calculate(int precision) {
    // Only pass the number of inputs the formula expects
    final inputCount = _currentFormula.inputs.length;
    final variables = List<double>.generate(inputCount, (index) {
      return double.tryParse(_inputs[index]) ?? 0.0;
    }, growable: false);

    try {
      // Use safe evaluation with full error handling
      final res = _currentFormula.evaluateSafe(variables);

      // Handle errors first
      if (res.hasError) {
        _result = res.error!;
        notifyListeners();
        return;
      }

      // Handle string results (like midpoint coordinates)
      if (res.isStringResult && res.stringValue != null) {
        _result = res.stringValue!;
      }
      // Handle numeric results
      else if (res.value != null) {
        final value = res.value!;

        if (value.isNaN) {
          _result = 'Undefined';
        } else if (value.isInfinite) {
          _result = value > 0 ? 'Infinity' : '-Infinity';
        } else if (value.abs() > 1e15) {
          _result = value > 0 ? '∞' : '-∞';
        } else if (value.abs() > 1000000 ||
            (value.abs() < 0.0001 && value != 0)) {
          _result = value.toStringAsExponential(precision > 4 ? 4 : precision);
        } else {
          var formatted = value.toStringAsFixed(precision);
          if (formatted.contains('.')) {
            formatted = formatted.replaceFirst(_trailingZerosPattern, '');
            if (formatted.endsWith('.')) {
              formatted = formatted.substring(0, formatted.length - 1);
            }
          }
          _result = formatted;
        }
      } else {
        _result = 'Error';
      }
    } catch (e, stack) {
      debugPrint('ScienceProvider evaluation error: $e\n$stack');
      _result = 'Err: $e';
    }

    notifyListeners();
  }
}
