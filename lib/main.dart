import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/glass/glass_config.dart';
import 'core/glass/glass_diagnostics.dart';
import 'core/glass/glass_motion.dart';
import 'core/glass/glass_quality_manager.dart';
import 'core/glass/glass_runtime.dart';
import 'core/glass/glass_theme.dart';
import 'core/performance/rendering_monitor.dart';
import 'core/theme.dart';
import 'providers/calculator_provider.dart';
import 'providers/converter_provider.dart';
import 'providers/science_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_entry_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set edge-to-edge mode for Android to allow content to flow under system bars
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeProvider = ThemeProvider();
  final qualityManager = GlassQualityManager();
  final diagnostics = GlassDiagnostics();
  qualityManager.setDiagnostics(diagnostics);

  // Load persisted preferences before the first frame.
  await Future.wait([themeProvider.init(), qualityManager.init()]);

  // Pre-warm glass shaders where supported (auto defers on Android GLES to
  // avoid first-frame stalls) and enable debug performance monitoring only in
  // non-release builds.
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: !kReleaseMode);
  if (!kReleaseMode) {
    RenderingMonitor.instance.start();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: qualityManager),
        ChangeNotifierProvider.value(value: diagnostics),
        ChangeNotifierProvider(create: (_) => ConverterProvider()),
        ChangeNotifierProvider(create: (_) => ScienceProvider()),
      ],
      child: const InfiCalcApp(),
    ),
  );
}

class InfiCalcApp extends StatelessWidget {
  const InfiCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select((ThemeProvider p) => p.interfaceMode);
    final palette = context.select((ThemeProvider p) => p.palette);
    final qualityPreference = context.select(
      (GlassQualityManager p) => p.preference,
    );

    final platformBrightness =
        MediaQuery.maybePlatformBrightnessOf(context) ??
        WidgetsBinding.instance.platformDispatcher.platformBrightness;

    final isDark = switch (mode) {
      InterfaceMode.auto => platformBrightness == Brightness.dark,
      InterfaceMode.dark => true,
      InterfaceMode.light => false,
    };

    final systemUiOverlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );

    final qualityConfig = GlassQualityConfig.forPreference(qualityPreference);
    final diagnostics = context.read<GlassDiagnostics>();
    final adaptiveConfig = qualityConfig.toPackageConfig(
      onDiagnostic: diagnostics.recordDiagnostic,
    );

    // LiquidGlassWidgets.wrap installs GlassTheme + GlassAdaptiveScope above
    // MaterialApp. Changing the quality preference updates the scope in place
    // without rebuilding Navigator state.
    return LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      adaptiveConfig: adaptiveConfig,
      theme: buildGlassThemeData(qualityPreference),
      respectSystemAccessibility: true,
      brightnessResolver: (ctx) => Theme.maybeBrightnessOf(ctx),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemUiOverlayStyle,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'InfiCalc',
          theme: CosmicTheme.getTheme(isDark, palette),
          initialRoute: '/',
          builder: (context, child) {
            final theme = Theme.of(context);
            return GlassRuntimeScope(
              preference: qualityPreference,
              child: GlassLightingScope(
                child: cupertino.CupertinoTheme(
                  data: cupertino.CupertinoThemeData(
                    brightness: theme.brightness,
                    primaryColor: theme.colorScheme.primary,
                    scaffoldBackgroundColor: Colors.transparent,
                    barBackgroundColor: Colors.transparent,
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
          routes: {
            '/': (context) => const SplashScreen(),
            '/main': (context) => const MainEntryScreen(),
          },
        ),
      ),
    );
  }
}
