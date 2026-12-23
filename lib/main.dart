import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/calculator_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/converter_provider.dart';
import 'providers/science_provider.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/main_entry_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set edge-to-edge mode for Android to allow content to flow under system bars
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Load saved settings before the first frame so the app starts directly in
  // the user's theme without a startup flash or extra rebuild.
  final themeProvider = ThemeProvider();
  await themeProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemUiOverlayStyle,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'InfiCalc',
        theme: CosmicTheme.getTheme(isDark, palette),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/main': (context) => const MainEntryScreen(),
        },
      ),
    );
  }
}
