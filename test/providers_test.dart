import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:inficalc/providers/calculator_provider.dart';
import 'package:inficalc/providers/converter_provider.dart';
import 'package:inficalc/providers/theme_provider.dart';

void main() {
  setUpAll(() {
    GoogleFontsLite.config.allowRuntimeFetching = false;
  });

  group('CalculatorProvider', () {
    test('evaluates basic arithmetic and records history', () {
      final calc = CalculatorProvider();
      calc.append('7');
      calc.append('+');
      calc.append('5');
      calc.calculate(2);

      expect(calc.result, '12');
      expect(calc.expression, isEmpty);
      expect(calc.history.first, '7+5 = 12');
    });

    test('respects decimal precision and trims trailing zeros', () {
      final calc = CalculatorProvider();
      calc.setExpression('1/3');
      calc.calculate(4);
      expect(calc.result, '0.3333');

      calc.setExpression('2/2');
      calc.calculate(4);
      expect(calc.result, '1');
    });

    test('handles functions, percentage, square root and powers', () {
      final calc = CalculatorProvider();
      calc.append('sin');
      expect(calc.expression, 'sin(');
      calc.append('0');
      calc.calculate(2);
      expect(calc.result, '0');

      calc.setExpression('50%');
      calc.calculate(2);
      expect(calc.result, '0.5');

      calc.setExpression('√(9)+2^3');
      calc.calculate(2);
      expect(calc.result, '11');
    });

    test('smart delete removes whole function names', () {
      final calc = CalculatorProvider();
      calc.append('asin');
      calc.append('1');
      calc.delete();
      expect(calc.expression, 'asin(');
      calc.delete();
      expect(calc.expression, isEmpty);
    });

    test('operator on empty expression reuses previous result', () {
      final calc = CalculatorProvider();
      calc.setExpression('10');
      calc.calculate(2);
      calc.append('+');
      calc.append('5');
      calc.calculate(2);
      expect(calc.result, '15');
    });

    test('invalid expression yields Error', () {
      final calc = CalculatorProvider();
      calc.setExpression('2+++');
      calc.calculate(2);
      expect(calc.result, 'Error');
    });
  });

  group('ConverterProvider', () {
    test('converts length and temperature', () {
      final converter = ConverterProvider();
      converter.appendInput('1', 2);
      expect(converter.outputVal, '0');

      converter.updateUnits('Kilometers', 'Meters', 2);
      converter.clear();
      converter.appendInput('1', 2);
      expect(converter.outputVal, '1000');

      converter.updateCategory('TEMPERATURE');
      converter.updateUnits('Celsius', 'Fahrenheit', 2);
      converter.clear();
      converter.appendInput('100', 2);
      expect(converter.outputVal, '212');
    });

    test('notifies listeners once per action', () {
      final converter = ConverterProvider();
      var notifications = 0;
      converter.addListener(() => notifications++);

      converter.appendInput('5', 2);
      expect(notifications, 1);

      converter.updateUnits('Meters', 'Kilometers', 2);
      expect(notifications, 2);

      converter.swapUnits(2);
      expect(notifications, 3);
    });
  });

  group('ThemeProvider', () {
    test('setters notify once and clamp precision', () {
      final provider = ThemeProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider.setDecimalPrecision(20);
      expect(provider.decimalPrecision, 10);
      expect(notifications, 1);

      provider.setDecimalPrecision(10);
      expect(notifications, 1);

      provider.setPalette(PalettePreset.nebula);
      expect(provider.palette, PalettePreset.nebula);
      expect(notifications, 2);

      provider.toggleTrigBase();
      expect(provider.isDegreeMode, isFalse);
      expect(notifications, 3);
    });
  });
}
