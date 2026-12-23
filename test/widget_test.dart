import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:inficalc/core/theme.dart';
import 'package:inficalc/main.dart';
import 'package:inficalc/providers/calculator_provider.dart';
import 'package:inficalc/providers/converter_provider.dart';
import 'package:inficalc/providers/science_provider.dart';
import 'package:inficalc/providers/theme_provider.dart';
import 'package:inficalc/screens/calculator_home.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Widget _withProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => ConverterProvider()),
      ChangeNotifierProvider(create: (_) => ScienceProvider()),
    ],
    child: child,
  );
}

void main() {
  setUpAll(() {
    // Keep widget tests offline and fast.
    GoogleFontsLite.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(_withProviders(const InfiCalcApp()));

    expect(find.text('InfiCalc'), findsOneWidget);

    // Dispose the splash screen so its navigation timer is cancelled cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Calculator keypad evaluates an expression', (tester) async {
    final calc = CalculatorProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CalculatorProvider>.value(value: calc),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: MaterialApp(
          theme: CosmicTheme.getTheme(true, PalettePreset.iconic),
          home: const CalculatorHome(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('7'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('='));
    await tester.pump();

    expect(calc.result, '12');
    expect(calc.history, contains('7+5 = 12'));

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
