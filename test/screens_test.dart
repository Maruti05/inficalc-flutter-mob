import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:inficalc/core/glass/glass_quality_manager.dart';
import 'package:inficalc/core/theme.dart';
import 'package:inficalc/data/formulas.dart';
import 'package:inficalc/providers/calculator_provider.dart';
import 'package:inficalc/providers/converter_provider.dart';
import 'package:inficalc/providers/science_provider.dart';
import 'package:inficalc/providers/theme_provider.dart';
import 'package:inficalc/screens/history_screen.dart';
import 'package:inficalc/screens/main_entry_screen.dart';
import 'package:inficalc/screens/mathematics_screen.dart';
import 'package:inficalc/screens/privacy_policy_screen.dart';
import 'package:inficalc/screens/settings_screen.dart';
import 'package:inficalc/screens/unit_converter_screen.dart';
import 'package:inficalc/services/update_service.dart';
import 'package:inficalc/widgets/common/app_bottom_navigation_bar.dart';
import 'package:inficalc/widgets/formula_info_card.dart';
import 'package:inficalc/widgets/update_dialog.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

Future<void> _usePhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Widget _app({
  required Widget home,
  CalculatorProvider? calculator,
  ConverterProvider? converter,
  ScienceProvider? science,
  ThemeProvider? theme,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<CalculatorProvider>.value(
        value: calculator ?? CalculatorProvider(),
      ),
      ChangeNotifierProvider<ConverterProvider>.value(
        value: converter ?? ConverterProvider(),
      ),
      ChangeNotifierProvider<ScienceProvider>.value(
        value: science ?? ScienceProvider(),
      ),
      ChangeNotifierProvider<ThemeProvider>.value(
        value: theme ?? ThemeProvider(),
      ),
      ChangeNotifierProvider<GlassQualityManager>(
        create: (_) => GlassQualityManager(),
      ),
    ],
    child: MaterialApp(
      theme: CosmicTheme.getTheme(true, PalettePreset.iconic),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: true, reduceMotion: true),
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFontsLite.config.allowRuntimeFetching = false;
    PackageInfo.setMockInitialValues(
      appName: 'InfiCalc',
      packageName: 'com.vedica.labs.ind.app.inficalc',
      version: '1.1.3',
      buildNumber: '6',
      buildSignature: '',
    );
  });

  testWidgets('Unit converter screen renders and handles input', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    final converter = ConverterProvider();
    await tester.pumpWidget(
      _app(home: const UnitConverterScreen(), converter: converter),
    );

    expect(find.text('UNIT CONVERTER'), findsOneWidget);
    expect(find.byType(GlassSegmentedControl), findsNothing);
    expect(find.byType(GlassPullDownButton), findsNWidgets(3));
    await tester.tap(find.text('7'));
    await tester.pump();
    expect(converter.inputVal, '7');

    // Category selector is a native full-width pull-down menu.
    await tester.tap(find.text('LENGTH'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MASS').last);
    await tester.pumpAndSettle();
    expect(converter.currentCategory, 'MASS');
    expect(converter.fromUnit, 'Kilograms');

    // Switch back to Length for the unit selector check.
    await tester.tap(find.text('MASS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LENGTH').last);
    await tester.pumpAndSettle();
    expect(converter.currentCategory, 'LENGTH');

    // Native iOS pull-down unit selector opens the glass menu and selects.
    expect(find.text('Kilometers'), findsOneWidget);
    await tester.tap(find.text('Kilometers'));
    await tester.pumpAndSettle();
    expect(find.text('Miles'), findsWidgets);
    await tester.tap(find.text('Miles').last);
    await tester.pumpAndSettle();
    expect(converter.toUnit, 'Miles');

    // Swap button is a reusable AppIconButton.
    await tester.tap(find.byTooltip('Swap units'));
    await tester.pump();
    expect(converter.fromUnit, 'Miles');
  });

  testWidgets('Mathematics screen renders shared inputs and chips', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    final science = ScienceProvider()..resetForCategory('MATH');
    await tester.pumpWidget(
      _app(home: const MathematicsScreen(), science: science),
    );

    expect(find.text('MATHEMATICS'), findsOneWidget);
    expect(find.byType(GlassTextField), findsWidgets);
    await tester.enterText(find.byType(GlassTextField).first, '5');
    await tester.pump();
    expect(science.result, isNotEmpty);
  });

  testWidgets('History screen shows entries and clear dialog', (tester) async {
    await _usePhoneSize(tester);
    final calc = CalculatorProvider()
      ..setExpression('2+2')
      ..calculate(2);
    await tester.pumpWidget(
      _app(home: const HistoryScreen(), calculator: calc),
    );

    expect(find.text('2+2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear history'));
    await tester.pumpAndSettle();
    expect(find.text('Clear History?'), findsOneWidget);

    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(calc.history, isNotEmpty);

    await tester.tap(find.byTooltip('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CLEAR ALL'));
    await tester.pumpAndSettle();
    expect(calc.history, isEmpty);
    expect(find.text('No history yet'), findsOneWidget);
  });

  testWidgets('Settings screen renders reusable tiles and toggles', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    final theme = ThemeProvider();
    await tester.pumpWidget(_app(home: const SettingsScreen(), theme: theme));
    await tester.pump();

    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('Color Palette'), findsOneWidget);
    expect(find.text('Decimal Precision'), findsOneWidget);

    await tester.tap(find.text('RAD'));
    await tester.pumpAndSettle();
    expect(theme.isDegreeMode, isFalse);

    await tester.tap(find.byTooltip('Increase precision'));
    await tester.pumpAndSettle();
    expect(theme.decimalPrecision, 3);
  });

  testWidgets('Privacy policy renders markdown natively', (tester) async {
    await _usePhoneSize(tester);
    await tester.pumpWidget(_app(home: const PrivacyPolicyScreen()));

    expect(find.text('Privacy Policy'), findsWidgets);
    expect(find.byType(SelectionArea), findsOneWidget);
    expect(
      find.textContaining('1. Overview', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Update dialog renders with shared surface and buttons', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    await tester.pumpWidget(
      _app(
        home: Scaffold(body: UpdateDialog(updateService: UpdateService())),
      ),
    );

    expect(find.text('New Update Available'), findsOneWidget);
    expect(find.text('UPDATE NOW'), findsOneWidget);
    expect(find.text('LATER'), findsOneWidget);
  });

  testWidgets('Main entry screen switches tabs via AppBottomNavigationBar', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    await tester.pumpWidget(_app(home: const MainEntryScreen()));
    await tester.pump();

    expect(find.text('Calc'), findsWidgets);
    expect(find.text('Units'), findsWidgets);
    expect(find.text('Mathematics'), findsNothing);
    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
    expect(find.byType(GlassTabBar), findsOneWidget);

    Future<void> tapDirectTab(int index) async {
      final bar = tester.getRect(find.byType(GlassTabBar));
      const horizontalPadding = 21.0;
      const extraButtonSize = 54.0;
      const spacing = 8.0;
      final tabWidth =
          (bar.width - horizontalPadding * 2 - extraButtonSize - spacing) / 2;
      await tester.tapAt(
        Offset(
          bar.left + horizontalPadding + tabWidth * (index + 0.5),
          bar.center.dy,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openSciencePopover() async {
      final outlined = find.byIcon(Icons.science_outlined);
      final selected = find.byIcon(Icons.science);
      await tester.tap(
        outlined.evaluate().isNotEmpty ? outlined.first : selected.first,
      );
      await tester.pumpAndSettle();
    }

    await tapDirectTab(1);
    expect(find.text('UNIT CONVERTER'), findsOneWidget);

    await openSciencePopover();
    expect(find.text('Scientific Calc'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Chemistry'), findsOneWidget);
    await tester.tap(find.text('Scientific Calc').last);
    await tester.pumpAndSettle();
    expect(find.text('Scientific'), findsOneWidget);
    expect(find.text('TRIG'), findsOneWidget);
    expect(find.byTooltip('Toggle Scientific Mode'), findsNothing);

    await openSciencePopover();
    await tester.tap(find.text('Mathematics').last);
    await tester.pumpAndSettle();
    expect(find.text('MATHEMATICS'), findsOneWidget);

    await openSciencePopover();
    await tester.tap(find.text('Chemistry').last);
    await tester.pumpAndSettle();
    expect(find.text('CHEMISTRY'), findsOneWidget);

    await tapDirectTab(0);
    expect(find.text('InfiCalc'), findsOneWidget);
  });

  testWidgets('Formula info card switches tabs through AppTabBar', (
    tester,
  ) async {
    await _usePhoneSize(tester);
    const info = FormulaInfo(
      description: 'Sample description',
      realWorldUses: 'Sample use',
      history: 'Sample history',
      variables: [FormulaVariable(symbol: 'x', name: 'Distance', unit: 'm')],
    );
    await tester.pumpWidget(
      _app(
        home: const Scaffold(
          body: SingleChildScrollView(
            child: FormulaInfoCard(info: info, primaryColor: Colors.blue),
          ),
        ),
      ),
    );

    expect(find.text('DESCRIPTION'), findsOneWidget);
    expect(find.text('Sample description'), findsOneWidget);
    expect(find.text('REAL WORLD USES'), findsOneWidget);
    expect(find.text('Sample use'), findsOneWidget);
    await tester.tap(find.text('VARIABLES'));
    await tester.pumpAndSettle();
    expect(find.text('x'), findsOneWidget);
    expect(find.text('Distance'), findsOneWidget);
    expect(find.text('Unit: m'), findsOneWidget);
    expect(find.text('COPY ALL'), findsOneWidget);

    await tester.tap(find.text('HISTORY'));
    await tester.pumpAndSettle();
    expect(find.text('ORIGIN & DISCOVERY'), findsOneWidget);
    expect(find.text('Sample history'), findsOneWidget);
    expect(find.text('FORMULA AT A GLANCE'), findsNothing); // equation not passed
  });
}
