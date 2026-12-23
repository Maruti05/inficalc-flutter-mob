import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

class CalculatorProvider with ChangeNotifier {
  static const int _maxHistoryEntries = 100;

  static const Set<String> _leadingOperators = {'/', '*', '+', 'x'};
  static const Set<String> _parenthesisFunctions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'log',
    'ln',
    'abs',
    '√',
  };

  /// Ordered longest-first so `asin(` is removed before `sin(`.
  static const List<String> _deletePatterns = [
    'asin(',
    'acos(',
    'atan(',
    'sin(',
    'cos(',
    'tan(',
    'log(',
    'abs(',
    'ln(',
    '√(',
  ];

  static final RegExp _percentPattern = RegExp(r'(\d+\.?\d*)%');
  static final RegExp _trailingZerosPattern = RegExp(r'0*$');

  // Reused across calculations to avoid re-instantiating the PetitParser
  // grammar on every `=` press.
  static final ExpressionParser _parser = GrammarParser();

  String _expression = '';
  String _result = '0';
  final List<String> _history = [];

  String get expression => _expression;
  String get result => _result;
  List<String> get history => _history;

  void setExpression(String text) {
    if (_expression == text) return;
    _expression = text;
    notifyListeners();
  }

  void append(String text) {
    if (text.isEmpty) return;

    if (_expression.isEmpty && _leadingOperators.contains(text)) {
      if (_result != 'Error' && _result != '0' && _result != '∞') {
        _expression = '$_result$text';
      } else {
        return; // Don't start with operator unless result is available
      }
    } else if (_parenthesisFunctions.contains(text)) {
      _expression += '$text(';
    } else if (text == 'x²') {
      _expression += '^2';
    } else if (text == 'xⁿ') {
      _expression += '^';
    } else if (text == 'n!') {
      _expression += '!';
    } else if (text == 'π') {
      _expression += 'pi';
    } else if (text == 'e') {
      _expression += 'e';
    } else if (text == 'φ') {
      _expression += '1.6180339887';
    } else if (text == '√2') {
      _expression += '1.4142135624';
    } else if (text == 'ln2') {
      _expression += '0.6931471806';
    } else if (text == 'log2e') {
      _expression += '1.4426950409';
    } else if (text == '( )') {
      final openBraces = '('.allMatches(_expression).length;
      final closeBraces = ')'.allMatches(_expression).length;
      _expression += (openBraces > closeBraces) ? ')' : '(';
    } else if (text == '+/-') {
      if (_expression.startsWith('-')) {
        _expression = _expression.substring(1);
      } else if (_expression.isNotEmpty) {
        _expression = '-$_expression';
      }
    } else {
      _expression += text;
    }

    notifyListeners();
  }

  void clear() {
    if (_expression.isEmpty && _result == '0') return;
    _expression = '';
    _result = '0';
    notifyListeners();
  }

  void delete() {
    if (_expression.isEmpty) return;

    // Smart delete: remove whole function names (sin, cos, etc.) not just one char.
    var removedFunction = false;
    for (final pattern in _deletePatterns) {
      if (_expression.endsWith(pattern)) {
        _expression = _expression.substring(
          0,
          _expression.length - pattern.length,
        );
        removedFunction = true;
        break;
      }
    }
    if (!removedFunction) {
      _expression = _expression.substring(0, _expression.length - 1);
    }
    notifyListeners();
  }

  void calculate(int precision) {
    if (_expression.isEmpty) return;

    try {
      var cleanedExpression = _expression
          .replaceAll('x', '*')
          .replaceAll('√', 'sqrt')
          .replaceAll('÷', '/');

      // Handle percentage: convert "50%" to "(50/100)".
      cleanedExpression = cleanedExpression.replaceAllMapped(
        _percentPattern,
        (match) => '(${match.group(1)}/100)',
      );

      // Auto-close missing braces for user convenience.
      final openBraces = '('.allMatches(cleanedExpression).length;
      final closeBraces = ')'.allMatches(cleanedExpression).length;
      if (openBraces > closeBraces) {
        cleanedExpression += ')' * (openBraces - closeBraces);
      }

      final expression = _parser.parse(cleanedExpression);
      final result = RealEvaluator().evaluate(expression).toDouble();

      // Handle special float values.
      if (result.isInfinite) {
        _result = '∞';
        notifyListeners();
        return;
      }
      if (result.isNaN) {
        _result = 'Error';
        notifyListeners();
        return;
      }

      var formatted = result.toStringAsFixed(precision);

      // Clean up result: remove trailing zeros and decimal point if unnecessary.
      if (formatted.contains('.')) {
        formatted = formatted.replaceFirst(_trailingZerosPattern, '');
        if (formatted.endsWith('.')) {
          formatted = formatted.substring(0, formatted.length - 1);
        }
      }

      _result = formatted;
      _history.insert(0, '$_expression = $_result');
      if (_history.length > _maxHistoryEntries) {
        _history.removeLast();
      }
      _expression = '';
      notifyListeners();
    } catch (e) {
      _result = 'Error';
      notifyListeners();
    }
  }

  void clearHistory() {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
  }
}
