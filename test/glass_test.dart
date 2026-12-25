import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:inficalc/core/glass/glass_config.dart';
import 'package:inficalc/core/glass/glass_design_config.dart';
import 'package:inficalc/core/glass/glass_diagnostics.dart';
import 'package:inficalc/core/glass/glass_performance_config.dart';
import 'package:inficalc/core/glass/glass_quality_manager.dart';
import 'package:inficalc/core/glass/glass_runtime.dart';
import 'package:inficalc/core/performance/device_capability.dart';
import 'package:inficalc/core/theme.dart';
import 'package:inficalc/providers/calculator_provider.dart';
import 'package:inficalc/providers/theme_provider.dart';
import 'package:inficalc/screens/calculator_home.dart';
import 'package:inficalc/screens/history_screen.dart';
import 'package:inficalc/widgets/common/app_background.dart';
import 'package:inficalc/widgets/common/app_bottom_navigation_bar.dart';
import 'package:inficalc/widgets/common/app_button.dart';
import 'package:inficalc/widgets/common/app_choice.dart';
import 'package:inficalc/widgets/common/app_dialog.dart';
import 'package:inficalc/widgets/common/app_scaffold.dart';
import 'package:inficalc/widgets/common/app_segmented_control.dart';
import 'package:inficalc/widgets/common/app_snack_bar.dart';
import 'package:inficalc/widgets/common/app_surface.dart';
import 'package:inficalc/widgets/common/app_tab_bar.dart';
import 'package:inficalc/widgets/calculator_button.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<void> _usePhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Widget _wrap({
  required Widget child,
  GlassQualityPreference preference = GlassQualityPreference.automatic,
  bool reduceMotion = false,
  bool reduceTransparency = false,
  Brightness brightness = Brightness.dark,
}) {
  final media = MediaQueryData(
    size: const Size(390, 844),
    disableAnimations: reduceMotion,
    reduceMotion: reduceMotion,
    highContrast: reduceTransparency,
  );
  return MaterialApp(
    theme: CosmicTheme.getTheme(
      brightness == Brightness.dark,
      PalettePreset.iconic,
    ),
    builder: (context, child) => GlassRuntimeScope(
      preference: preference,
      child: GlassRuntime(
        data: GlassRuntimeData(
          preference: preference,
          solidFallback: preference.isSolidOnly || reduceTransparency,
          reduceMotion: reduceMotion,
          effectiveQuality: preference.fixedQuality,
        ),
        // Override MediaQuery for deterministic tests, matching the runtime
        // scopes installed above the Navigator in main.dart.
        child: MediaQuery(data: media, child: child ?? const SizedBox.shrink()),
      ),
    ),
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFontsLite.config.allowRuntimeFetching = false;
  });

  group('GlassQualityPreference / config', () {
    test('maps every user preference to the four rendering levels', () {
      final automatic = GlassQualityConfig.forPreference(
        GlassQualityPreference.automatic,
      );
      expect(automatic.adaptive, isTrue);
      expect(automatic.initialQuality, isNull);
      expect(automatic.minQuality, GlassQuality.minimal);
      expect(automatic.maxQuality, GlassQuality.premium);

      for (final (pref, quality) in [
        (GlassQualityPreference.premium, GlassQuality.premium),
        (GlassQualityPreference.standard, GlassQuality.standard),
        (GlassQualityPreference.minimal, GlassQuality.minimal),
      ]) {
        final config = GlassQualityConfig.forPreference(pref);
        expect(config.adaptive, isFalse, reason: pref.name);
        expect(config.minQuality, quality, reason: pref.name);
        expect(config.maxQuality, quality, reason: pref.name);
        expect(config.initialQuality, quality, reason: pref.name);
        expect(pref.fixedQuality, quality);
        expect(pref.isSolidOnly, isFalse);
      }

      final battery = GlassQualityConfig.forPreference(
        GlassQualityPreference.batterySaver,
      );
      expect(battery.adaptive, isFalse);
      expect(battery.initialQuality, GlassQuality.minimal);
      expect(battery.allowStepUp, isFalse);
      expect(battery.frostStep, isFalse);
      expect(GlassQualityPreference.batterySaver.isSolidOnly, isTrue);
      expect(
        GlassQualityPreference.batterySaver.fixedQuality,
        GlassQuality.minimal,
      );
    });

    test('forwards diagnostic callback and refresh-rate adaptation', () {
      final diagnostics = <GlassAdaptiveDiagnostic>[];
      final packageConfig = const GlassQualityConfig().toPackageConfig(
        onDiagnostic: diagnostics.add,
      );
      expect(packageConfig.minQuality, GlassQuality.minimal);
      expect(packageConfig.maxQuality, GlassQuality.premium);
      expect(packageConfig.adaptToDisplayRefreshRate, isTrue);
      expect(packageConfig.allowStepUp, isTrue);
      expect(packageConfig.frostStep, isTrue);
      expect(packageConfig.onDiagnostic, isNotNull);
    });
  });

  group('GlassDesignConfig', () {
    test(
      'builds iOS 27 theme with controlled material, lighting and motion',
      () {
        final theme = GlassDesignConfig.ios27.toThemeData();
        expect(theme.style, GlassStyle.ios27);
        expect(theme.light.settings?.thickness, 32);
        expect(theme.light.settings?.refractiveIndex, 1.24);
        expect(theme.light.settings?.frostWeight, 2.0);
        expect(theme.dark.settings?.frostWeight, 1.0);
        expect(theme.dark.settings?.bodyShade, 0.28);
        expect(theme.interaction.stretch, 0.42);
        expect(theme.interaction.interactionScale, 1.14);

        final tuned = GlassDesignConfig.ios27.copyWith(
          stretch: 0.1,
          interactionScale: 1.05,
          glowBlurRadius: 10,
          backgroundGlowOpacity: 0.5,
          tabBarHeight: 58,
        );
        final tunedTheme = tuned.toThemeData();
        expect(tunedTheme.interaction.stretch, 0.1);
        expect(tunedTheme.interaction.interactionScale, 1.05);
        expect(tunedTheme.light.glowColors?.glowBlurRadius, 10);
        expect(tuned.backgroundGlowOpacity, 0.5);
        expect(tuned.tabBarHeight, 58);

        final reduced = tuned.toThemeData(reduceMotion: true);
        expect(reduced.interaction.stretch, 0.0);
        expect(reduced.interaction.interactionScale, 1.0);
        expect(reduced.interaction.anchorStretch, isFalse);
      },
    );
  });

  group('DeviceCapability / GlassPerformanceConfig', () {
    const high = DeviceCapability(
      isWeb: false,
      platform: TargetPlatform.android,
      supportsShaderFilters: true,
      cpuCores: 8,
      totalMemoryMb: 8192,
      memoryClassMb: 512,
    );
    const lowRam = DeviceCapability(
      isWeb: false,
      platform: TargetPlatform.android,
      supportsShaderFilters: true,
      cpuCores: 4,
      totalMemoryMb: 2048,
      memoryClassMb: 128,
      isLowRamDevice: true,
    );
    const noShaders = DeviceCapability(
      isWeb: false,
      platform: TargetPlatform.android,
      supportsShaderFilters: false,
      cpuCores: 8,
      totalMemoryMb: 8192,
      memoryClassMb: 512,
    );
    const powerSave = DeviceCapability(
      isWeb: false,
      platform: TargetPlatform.android,
      supportsShaderFilters: true,
      cpuCores: 8,
      totalMemoryMb: 8192,
      memoryClassMb: 512,
      isPowerSaveMode: true,
    );

    test('classifies devices from shader, CPU and memory signals', () {
      expect(high.performanceTier, GlassPerformanceTier.high);
      expect(high.supportsPremiumRefraction, isTrue);
      expect(lowRam.performanceTier, GlassPerformanceTier.constrained);
      expect(lowRam.isMemoryConstrained, isTrue);
      expect(noShaders.performanceTier, GlassPerformanceTier.constrained);
      expect(noShaders.supportsPremiumRefraction, isFalse);
      expect(
        const DeviceCapability(
          isWeb: true,
          platform: TargetPlatform.android,
          supportsShaderFilters: true,
        ).performanceTier,
        GlassPerformanceTier.constrained,
      );
    });

    test('automatic on a high-end device starts at the adaptive ceiling', () {
      final config = GlassPerformanceConfig.resolve(
        GlassQualityPreference.automatic,
        capability: high,
      );
      expect(config.adaptive, isTrue);
      expect(config.maxQuality, GlassQuality.premium);
      expect(config.initialQuality, isNull);
      expect(config.frostStep, isTrue);
      expect(config.allowStepUp, isTrue);
      expect(config.enablePremiumLensWarp, isFalse);
      expect(config.enableHighQualityMasking, isFalse);
      expect(config.enableDynamicLighting, isFalse);
      expect(config.controlQuality, GlassQuality.standard);
      expect(config.tabBarIndicatorQuality, GlassQuality.standard);
      expect(config.tabBarBackgroundQuality, GlassQuality.standard);
      expect(config.warmupPremiumThresholdMs, 20.0);
      expect(config.effectiveTargetFrameMs(120), 8);

      final package = config.toPackageConfig();
      expect(package.maxQuality, GlassQuality.premium);
      expect(package.adaptToDisplayRefreshRate, isTrue);
      expect(package.minimalOpacity, 0.55);
    });

    test('constrained devices fall back without breaking the app', () {
      final low = GlassPerformanceConfig.resolve(
        GlassQualityPreference.automatic,
        capability: lowRam,
      );
      expect(low.ceiling, GlassQuality.standard);
      expect(low.maxQuality, GlassQuality.standard);
      expect(low.initialQuality, GlassQuality.standard);
      expect(low.allowStepUp, isFalse);
      expect(low.enablePremiumLensWarp, isFalse);
      expect(low.enableHighQualityMasking, isFalse);
      expect(low.enableDynamicLighting, isFalse);

      final shaderless = GlassPerformanceConfig.resolve(
        GlassQualityPreference.automatic,
        capability: noShaders,
      );
      expect(shaderless.ceiling, GlassQuality.minimal);
      expect(shaderless.maxQuality, GlassQuality.minimal);
      expect(shaderless.initialQuality, GlassQuality.minimal);
      expect(shaderless.enableGlassShaders, isFalse);
      expect(shaderless.controlQuality, GlassQuality.minimal);
      expect(shaderless.tabBarBackgroundQuality, GlassQuality.minimal);

      final saver = GlassPerformanceConfig.resolve(
        GlassQualityPreference.automatic,
        capability: powerSave,
      );
      expect(saver.ceiling, GlassQuality.minimal);
      expect(saver.maxQuality, GlassQuality.minimal);
      expect(saver.enableGlassShaders, isFalse);
      expect(saver.enableDynamicLighting, isFalse);
    });

    test(
      'fixed preferences, battery mode and reduced motion are respected',
      () {
        final premium = GlassPerformanceConfig.resolve(
          GlassQualityPreference.premium,
          capability: high,
        );
        expect(premium.adaptive, isFalse);
        expect(premium.maxQuality, GlassQuality.premium);
        expect(premium.initialQuality, GlassQuality.premium);

        final cappedPremium = GlassPerformanceConfig.resolve(
          GlassQualityPreference.premium,
          capability: lowRam,
        );
        expect(cappedPremium.maxQuality, GlassQuality.standard);
        expect(cappedPremium.initialQuality, GlassQuality.standard);

        final battery = GlassPerformanceConfig.resolve(
          GlassQualityPreference.batterySaver,
          capability: high,
        );
        expect(battery.adaptive, isFalse);
        expect(battery.maxQuality, GlassQuality.minimal);
        expect(battery.enableGlassShaders, isFalse);
        expect(battery.enablePremiumLensWarp, isFalse);
        expect(battery.enableDynamicLighting, isFalse);
        expect(battery.tabBarBackgroundQuality, GlassQuality.minimal);

        final reduced = GlassPerformanceConfig.resolve(
          GlassQualityPreference.automatic,
          capability: high,
          reduceMotion: true,
        );
        expect(reduced.enablePremiumLensWarp, isFalse);
        expect(reduced.enableHighQualityMasking, isFalse);
        expect(reduced.enableDynamicLighting, isFalse);
        expect(reduced.maxQuality, GlassQuality.premium);
      },
    );
  });

  group('GlassQualityManager', () {
    test('notifies once per change and ignores no-op writes', () {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final manager = GlassQualityManager();
      var notifications = 0;
      manager.addListener(() => notifications++);

      expect(manager.preference, GlassQualityPreference.automatic);
      manager.setPreference(GlassQualityPreference.standard);
      expect(manager.preference, GlassQualityPreference.standard);
      expect(notifications, 1);

      manager.setPreference(GlassQualityPreference.standard);
      expect(notifications, 1);

      manager.setPreference(GlassQualityPreference.batterySaver);
      expect(manager.preference, GlassQualityPreference.batterySaver);
      expect(manager.config.allowStepUp, isFalse);
      expect(notifications, 2);
    });

    test('persists preference across manager instances', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final first = GlassQualityManager();
      await first.init();
      expect(first.preference, GlassQualityPreference.automatic);
      first.setPreference(GlassQualityPreference.premium);
      // Allow the fire-and-forget SharedPreferences write to commit.
      await Future<void>.delayed(Duration.zero);

      final second = GlassQualityManager();
      await second.init();
      expect(second.preference, GlassQualityPreference.premium);
    });

    test('loads persisted index and clamps out-of-range values', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'glassQualityPreference': 3,
          });
      final manager = GlassQualityManager();
      await manager.init();
      expect(manager.preference, GlassQualityPreference.minimal);

      manager.updateFromPrefsIndex(99);
      expect(manager.preference, GlassQualityPreference.batterySaver);
      manager.updateFromPrefsIndex(null);
      expect(manager.preference, GlassQualityPreference.batterySaver);
    });
  });

  group('GlassDiagnostics', () {
    test('records effective quality and only notifies on change', () {
      final diagnostics = GlassDiagnostics();
      var notifications = 0;
      diagnostics.addListener(() => notifications++);

      diagnostics.record(GlassQuality.premium);
      expect(diagnostics.effectiveQuality, GlassQuality.premium);
      expect(notifications, 1);

      diagnostics.record(GlassQuality.premium);
      expect(notifications, 1);

      diagnostics.record(GlassQuality.standard);
      expect(diagnostics.effectiveQuality, GlassQuality.standard);
      expect(notifications, 2);
    });
  });

  group('GlassRuntime solid fallback', () {
    testWidgets('battery saver resolves solid surfaces with no glass nav', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      var picked = -1;
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          preference: GlassQualityPreference.batterySaver,
          reduceMotion: true,
          child: AppScaffold(
            title: 'FALLBACK',
            body: ListView(
              children: [
                AppSegmentedControl<int>(
                  segments: const [
                    AppSegment(value: 0, label: 'DEG'),
                    AppSegment(value: 1, label: 'RAD'),
                  ],
                  selected: 0,
                  expanded: true,
                  onChanged: (value) => picked = value,
                ),
                AppButton(label: 'APPLY', onPressed: () => tapped = true),
                const AppCard(child: Text('solid card')),
              ],
            ),
            bottomBar: AppBottomNavigationBar(
              items: const [
                AppNavItem(
                  icon: Icons.calculate_outlined,
                  selectedIcon: Icons.calculate,
                  label: 'Calc',
                ),
                AppNavItem(
                  icon: Icons.functions,
                  selectedIcon: Icons.functions,
                  label: 'Math',
                ),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      final runtime = tester
          .element(find.byType(AppSegmentedControl<int>))
          .glassRuntime;
      expect(runtime.solidFallback, isTrue);
      expect(runtime.effectiveQuality, GlassQuality.minimal);
      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(GlassTabBar), findsNothing);
      expect(find.byType(GlassSegmentedControl), findsNothing);
      expect(find.byType(GlassTabBar), findsNothing);

      await tester.tap(find.text('RAD'));
      await tester.pump();
      expect(picked, 1);

      await tester.tap(find.text('APPLY'));
      await tester.pump();
      expect(tapped, isTrue);

      expect(find.text('solid card'), findsOneWidget);
    });

    testWidgets('reduce transparency also forces solid fallback', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      await tester.pumpWidget(
        _wrap(
          reduceTransparency: true,
          reduceMotion: true,
          child: Builder(
            builder: (context) => Text(
              '${context.isSolidRendering}',
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('true'), findsOneWidget);
    });

    testWidgets('solid segmented tile layout and AppTabBar work', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      final controller = TabController(length: 3, vsync: const TestVSync());
      addTearDown(controller.dispose);
      String selected = 'TRIG';

      await tester.pumpWidget(
        _wrap(
          preference: GlassQualityPreference.batterySaver,
          reduceMotion: true,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                AppTabBar(
                  controller: controller,
                  tabs: const ['ONE', 'TWO', 'THREE'],
                ),
                SizedBox(
                  width: 340,
                  child: StatefulBuilder(
                    builder: (context, setState) => AppSegmentedControl<String>(
                      layout: AppSegmentedLayout.tile,
                      expanded: true,
                      segments: const [
                        AppSegment(
                          value: 'TRIG',
                          label: 'TRIG',
                          icon: Icons.change_history_rounded,
                        ),
                        AppSegment(
                          value: 'ALGEBRA',
                          label: 'ALGEBRA',
                          icon: Icons.functions_rounded,
                        ),
                      ],
                      selected: selected,
                      onChanged: (value) => setState(() => selected = value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(GlassSegmentedControl), findsNothing);
      await tester.tap(find.text('TWO'));
      await tester.pump();
      expect(controller.index, 1);

      await tester.tap(find.text('ALGEBRA'));
      await tester.pump();
      expect(selected, 'ALGEBRA');
    });
  });

  group('Reduced motion', () {
    testWidgets('runtime exposes reduceMotion and background is static', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      await tester.pumpWidget(
        _wrap(reduceMotion: true, child: const AppBackground()),
      );
      await tester.pump();

      final context = tester.element(find.byType(AppBackground));
      expect(context.glassRuntime.reduceMotion, isTrue);
      expect(context.isReduceMotionEnabled, isTrue);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets(
      'ambient background has no continuous ticker even with motion',
      (tester) async {
        await _usePhoneSize(tester);
        await tester.pumpWidget(
          _wrap(reduceMotion: false, child: const AppBackground()),
        );
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
      },
    );
  });

  group('Floating bottom navigation', () {
    testWidgets(
      'glass mode uses native GlassTabBar and solid fallback is transparent',
      (tester) async {
        await _usePhoneSize(tester);
        var selected = 0;

        Widget buildNav() => StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomNavigationBar(
              items: const [
                AppNavItem(
                  icon: Icons.calculate_outlined,
                  selectedIcon: Icons.calculate,
                  label: 'Calc',
                ),
                AppNavItem(
                  icon: Icons.functions,
                  selectedIcon: Icons.functions,
                  label: 'Math',
                ),
              ],
              selectedIndex: selected,
              onSelected: (value) => setState(() => selected = value),
            ),
          ),
        );

        await tester.pumpWidget(_wrap(reduceMotion: true, child: buildNav()));
        await tester.pump();
        expect(find.byType(GlassTabBar), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        final bar = tester.getRect(find.byType(GlassTabBar));
        final tabWidth = (bar.width - 32) / 2;
        await tester.tapAt(
          Offset(bar.left + 16 + tabWidth * 1.5, bar.center.dy),
        );
        await tester.pump();
        expect(selected, 1);

        selected = 0;
        await tester.pumpWidget(
          _wrap(
            preference: GlassQualityPreference.batterySaver,
            reduceMotion: true,
            child: buildNav(),
          ),
        );
        await tester.pump();
        expect(find.byType(GlassTabBar), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(AppBottomNavigationBar), findsOneWidget);
        expect(find.text('Calc'), findsOneWidget);
        expect(find.text('Math'), findsOneWidget);

        await tester.tap(find.text('Math'));
        await tester.pump();
        expect(selected, 1);
      },
    );
  });

  group('Glass button and display behaviour', () {
    testWidgets('calculator button triggers provider and keeps glass type', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      final calc = CalculatorProvider();
      await tester.pumpWidget(
        _wrap(
          reduceMotion: true,
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<CalculatorProvider>.value(value: calc),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ],
            child: const Material(
              type: MaterialType.transparency,
              child: Center(
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: CalculatorButton(label: '7'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(GlassButton), findsOneWidget);
      await tester.tap(find.text('7'));
      await tester.pump();
      expect(calc.expression, '7');
    });

    testWidgets('calculator display and keypad render on phone viewport', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      final calc = CalculatorProvider();
      await tester.pumpWidget(
        _wrap(
          reduceMotion: true,
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<CalculatorProvider>.value(value: calc),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ],
            child: const CalculatorHome(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('InfiCalc'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.byType(GlassButton), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('solid dialog renders and actions invoke callbacks', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      var confirmed = false;
      await tester.pumpWidget(
        _wrap(
          preference: GlassQualityPreference.batterySaver,
          reduceMotion: true,
          child: Builder(
            builder: (context) => Center(
              child: AppButton(
                label: 'OPEN',
                onPressed: () => AppDialog.show<void>(
                  context: context,
                  title: 'Clear History?',
                  message: 'This action cannot be undone.',
                  actions: [
                    AppDialogAction(
                      label: 'CANCEL',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    AppDialogAction(
                      label: 'CLEAR ALL',
                      isPrimary: true,
                      isDestructive: true,
                      onPressed: () {
                        confirmed = true;
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      expect(find.text('Clear History?'), findsOneWidget);
      expect(find.byType(AppDialogSurface), findsOneWidget);

      await tester.tap(find.text('CLEAR ALL'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
      expect(find.text('Clear History?'), findsNothing);
    });

    testWidgets('history clear dialog works in solid mode on screen', (
      tester,
    ) async {
      await _usePhoneSize(tester);
      final calc = CalculatorProvider()
        ..setExpression('2+2')
        ..calculate(2);
      await tester.pumpWidget(
        _wrap(
          preference: GlassQualityPreference.batterySaver,
          reduceMotion: true,
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<CalculatorProvider>.value(value: calc),
            ],
            child: const HistoryScreen(),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Clear history'));
      await tester.pumpAndSettle();
      expect(find.text('Clear History?'), findsOneWidget);
      await tester.tap(find.text('CLEAR ALL'));
      await tester.pumpAndSettle();
      expect(calc.history, isEmpty);
    });

    testWidgets(
      'solid fallback feedback uses Material SnackBar not GlassToast',
      (tester) async {
        await _usePhoneSize(tester);
        await tester.pumpWidget(
          _wrap(
            preference: GlassQualityPreference.batterySaver,
            reduceMotion: true,
            child: AppScaffold(
              title: 'TOAST',
              body: Builder(
                builder: (context) => Center(
                  child: AppButton(
                    label: 'SHOW',
                    onPressed: () => AppSnackBar.show(context, 'Solid notice'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.text('SHOW'));
        await tester.pump();
        expect(find.text('Solid notice'), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
        // GlassToast is an overlay widget with its own glass surface; no glass
        // toast should be inserted in solid mode.
        expect(find.byType(GlassToast), findsNothing);
      },
    );

    testWidgets('AppSwitch toggles in glass and solid modes', (tester) async {
      await _usePhoneSize(tester);
      for (final pref in [
        GlassQualityPreference.automatic,
        GlassQualityPreference.batterySaver,
      ]) {
        var value = false;
        await tester.pumpWidget(
          _wrap(
            preference: pref,
            reduceMotion: true,
            child: StatefulBuilder(
              builder: (context, setState) => Center(
                child: AppSwitch(
                  value: value,
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        if (pref == GlassQualityPreference.batterySaver) {
          expect(find.byType(Switch), findsOneWidget);
          expect(find.byType(GlassSwitch), findsNothing);
        } else {
          expect(find.byType(GlassSwitch), findsOneWidget);
        }
        await tester.tap(
          pref == GlassQualityPreference.batterySaver
              ? find.byType(Switch)
              : find.byType(GlassSwitch),
        );
        await tester.pump();
        expect(value, isTrue, reason: pref.name);
      }
    });
  });
}
