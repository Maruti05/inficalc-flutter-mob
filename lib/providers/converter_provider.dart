import 'package:flutter/foundation.dart';

class ConverterProvider with ChangeNotifier {
  static const Map<String, List<String>> _categories = {
    'LENGTH': ['Meters', 'Kilometers', 'Miles', 'Feet', 'Inches'],
    'MASS': ['Kilograms', 'Grams', 'Pounds', 'Ounces'],
    'SPEED': ['M/s', 'KM/h', 'MPH', 'Knots'],
    'TIME': ['Seconds', 'Minutes', 'Hours', 'Days', 'Weeks'],
    'VOLUME': ['Liters', 'Milliliters', 'Gallons', 'Quarts', 'Cups'],
    'TEMPERATURE': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'AREA': ['Square Meters', 'Square Feet', 'Acres', 'Hectares'],
    'DATA': ['Bits', 'Bytes', 'KB', 'MB', 'GB', 'TB'],
    'PRESSURE': ['Pascal', 'Bar', 'PSI', 'ATM'],
    'ENERGY': ['Joules', 'Calories', 'kWh'],
  };

  /// Conversion factor from each unit to its category's base unit.
  static const Map<String, Map<String, double>> _factors = {
    'LENGTH': {
      'Meters': 1.0,
      'Kilometers': 1000.0,
      'Miles': 1609.34,
      'Feet': 0.3048,
      'Inches': 0.0254,
    },
    'MASS': {
      'Kilograms': 1.0,
      'Grams': 0.001,
      'Pounds': 0.453592,
      'Ounces': 0.0283495,
    },
    'SPEED': {'M/s': 1.0, 'KM/h': 1 / 3.6, 'MPH': 0.44704, 'Knots': 0.514444},
    'TIME': {
      'Seconds': 1.0,
      'Minutes': 60.0,
      'Hours': 3600.0,
      'Days': 86400.0,
      'Weeks': 604800.0,
    },
    'VOLUME': {
      'Liters': 1.0,
      'Milliliters': 0.001,
      'Gallons': 3.78541,
      'Quarts': 0.946353,
      'Cups': 0.236588,
    },
    'AREA': {
      'Square Meters': 1.0,
      'Square Feet': 0.092903,
      'Acres': 4046.86,
      'Hectares': 10000.0,
    },
    'DATA': {
      'Bits': 1.0,
      'Bytes': 8.0,
      'KB': 8.0 * 1024,
      'MB': 8.0 * 1024 * 1024,
      'GB': 8.0 * 1024 * 1024 * 1024,
      'TB': 8.0 * 1024 * 1024 * 1024 * 1024,
    },
    'PRESSURE': {
      'Pascal': 1.0,
      'Bar': 100000.0,
      'PSI': 6894.76,
      'ATM': 101325.0,
    },
    'ENERGY': {'Joules': 1.0, 'Calories': 4.184, 'kWh': 3600000.0},
  };

  static final RegExp _trailingZerosPattern = RegExp(r'0*$');

  String _inputVal = '0';
  String _outputVal = '0';
  String _currentCategory = 'LENGTH';
  String _fromUnit = 'Meters';
  String _toUnit = 'Kilometers';

  String get inputVal => _inputVal;
  String get outputVal => _outputVal;
  String get fromUnit => _fromUnit;
  String get toUnit => _toUnit;
  String get currentCategory => _currentCategory;
  Map<String, List<String>> get categories => _categories;

  void updateCategory(String category) {
    _currentCategory = category;
    _fromUnit = _categories[category]![0];
    _toUnit = _categories[category]![1];
    _convert(12); // Default precision
    notifyListeners();
  }

  void updateUnits(String from, String to, int precision) {
    _fromUnit = from;
    _toUnit = to;
    _convert(precision);
    notifyListeners();
  }

  void swapUnits(int precision) {
    final temp = _fromUnit;
    _fromUnit = _toUnit;
    _toUnit = temp;
    _convert(precision);
    notifyListeners();
  }

  void appendInput(String val, int precision) {
    if (_inputVal == '0') {
      _inputVal = val == '.' ? '0.' : val;
    } else if (val == '.' && _inputVal.contains('.')) {
      return;
    } else {
      _inputVal += val;
    }
    _convert(precision);
    notifyListeners();
  }

  void clear() {
    if (_inputVal == '0' && _outputVal == '0') return;
    _inputVal = '0';
    _outputVal = '0';
    notifyListeners();
  }

  void delete(int precision) {
    if (_inputVal.length > 1) {
      _inputVal = _inputVal.substring(0, _inputVal.length - 1);
    } else {
      _inputVal = '0';
    }
    _convert(precision);
    notifyListeners();
  }

  /// Recomputes [_outputVal] without notifying listeners; callers decide when
  /// to notify so a single user action triggers at most one rebuild.
  void _convert(int precision) {
    final input = double.tryParse(_inputVal) ?? 0;
    final result = _convertValue(input);
    var formatted = result.toStringAsFixed(precision);

    if (formatted.contains('.')) {
      formatted = formatted.replaceFirst(_trailingZerosPattern, '');
      if (formatted.endsWith('.')) {
        formatted = formatted.substring(0, formatted.length - 1);
      }
    }
    _outputVal = formatted;
  }

  double _convertValue(double input) {
    if (_currentCategory == 'TEMPERATURE') {
      return _convertTemp(input, _fromUnit, _toUnit);
    }
    final factors = _factors[_currentCategory];
    if (factors == null) return input;
    final fromFactor = factors[_fromUnit] ?? 1.0;
    final toFactor = factors[_toUnit] ?? 1.0;
    return input * fromFactor / toFactor;
  }

  double _convertTemp(double val, String from, String to) {
    double celsius;
    if (from == 'Celsius') {
      celsius = val;
    } else if (from == 'Fahrenheit') {
      celsius = (val - 32) * 5 / 9;
    } else if (from == 'Kelvin') {
      celsius = val - 273.15;
    } else {
      celsius = val;
    }

    if (to == 'Celsius') {
      return celsius;
    } else if (to == 'Fahrenheit') {
      return (celsius * 9 / 5) + 32;
    } else if (to == 'Kelvin') {
      return celsius + 273.15;
    }
    return val;
  }
}
