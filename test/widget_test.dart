import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:inficalc/core/glass/glass_config.dart';
import 'package:inficalc/core/glass/glass_diagnostics.dart';
import 'package:inficalc/core/glass/glass_quality_manager.dart';
import 'package:inficalc/core/glass/glass_runtime.dart';
import 'package:inficalc/screens/main_entry_screen.dart';
import 'package:inficalc/widgets/common/app_bottom_navigation_bar.dart';
import 'package:inficalc/core/theme.dart';
import 'package:inficalc/main.dart';
import 'package:inficalc/providers/calculator_provider.dart';
import 'package:inficalc/providers/converter_provider.dart';
import 'package:inficalc/providers/science_provider.dart';
import 'package:inficalc/providers/theme_provider.dart';
import 'package:inficalc/screens/calculator_home.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Widget _withProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => GlassQualityManager()),
      ChangeNotifierProvider(create: (_) => GlassDiagnostics()),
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

  testWidgets(
    'Full app workflow preserves calculator state across quality changes',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(
            disableAnimations: true,
            reduceMotion: true,
          );
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();

      final calc = CalculatorProvider();
      final theme = ThemeProvider();
      final converter = ConverterProvider();
      final science = ScienceProvider();
      final quality = GlassQualityManager();
      final diagnostics = GlassDiagnostics();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<CalculatorProvider>.value(value: calc),
            ChangeNotifierProvider<ThemeProvider>.value(value: theme),
            ChangeNotifierProvider<ConverterProvider>.value(value: converter),
            ChangeNotifierProvider<ScienceProvider>.value(value: science),
            ChangeNotifierProvider<GlassQualityManager>.value(value: quality),
            ChangeNotifierProvider<GlassDiagnostics>.value(value: diagnostics),
          ],
          child: const InfiCalcApp(),
        ),
      );
      await tester.pump();
      expect(find.text('InfiCalc'), findsOneWidget);

      // Advance past the splash route timer and settle the route transition.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(MainEntryScreen), findsOneWidget);

      // Navigation is always the lightweight transparent bar, never GlassTabBar.
      expect(find.byType(GlassTabBar), findsNothing);
      expect(find.byType(AppBottomNavigationBar), findsOneWidget);

      // Complete a calculation through the glass keypad.
      for (final key in ['7', '+', '5', '=']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }
      expect(calc.result, '12');
      expect(calc.history, contains('7+5 = 12'));

      // Quality change must not reset calculator state.
      quality.setPreference(GlassQualityPreference.batterySaver);
      await tester.pumpAndSettle();
      expect(calc.result, '12');
      expect(
        tester.element(find.byType(MainEntryScreen)).glassRuntime.solidFallback,
        isTrue,
      );
      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);

      quality.setPreference(GlassQualityPreference.premium);
      await tester.pumpAndSettle();
      expect(calc.result, '12');
      expect(
        tester.element(find.byType(MainEntryScreen)).glassRuntime.solidFallback,
        isFalse,
      );

      // Theme switching updates the live Material theme without losing state.
      theme.setInterfaceMode(InterfaceMode.light);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(MainEntryScreen))).brightness,
        Brightness.light,
      );
      theme.setInterfaceMode(InterfaceMode.dark);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(MainEntryScreen))).brightness,
        Brightness.dark,
      );
      expect(calc.result, '12');

      // History sheet opens from the calculator toolbar and shows the entry.
      await tester.tap(find.byTooltip('History'));
      await tester.pumpAndSettle();
      expect(find.text('HISTORY LOG'), findsOneWidget);
      expect(find.text('7+5'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
