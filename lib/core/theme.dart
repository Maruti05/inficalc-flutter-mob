import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts_lite.dart';
import 'package:material_ui/material_ui.dart';

import 'design/app_design_tokens.dart';
import '../providers/theme_provider.dart';

/// Centralised typography for the app.
///
/// Styles are resolved once per font family (using the tree-shakeable
/// [GoogleFontsLite] entry point from google_fonts 9) instead of calling
/// `GoogleFonts.xxx(...)` on every widget build. Widgets should reuse these
/// base styles with `copyWith` or pull styles from `Theme.of(context)`.
abstract final class CosmicTypography {
  static final TextStyle inter = GoogleFontsLite.getFont('Inter');
  static final TextStyle spaceGrotesk = GoogleFontsLite.getFont(
    'Space Grotesk',
  );
  static final TextStyle robotoMono = GoogleFontsLite.getFont('Roboto Mono');

  static final TextTheme interTextTheme = GoogleFontsLite.getTextTheme('Inter');
}

class CosmicTheme {
  // --- ICONIC PALETTE (Original) ---
  static const Color iconicDarkBackground = Color(0xFF111319);
  static const Color iconicDarkSurfaceLowest = Color(0xFF0B0E14);
  static const Color iconicDarkSurfaceHigh = Color(0xFF272A30);
  static const Color iconicDarkPrimary = Color(0xFF1565C0);
  static const Color iconicDarkSecondary = Color(0xFF00897B);
  static const Color iconicOnSurface = Color(0xFFE1E2EA);
  static const Color iconicOnSurfaceVariant = Color(0xFFC2C6D4);

  // --- SLATE PALETTE ---
  static const Color slateDarkBackground = Color(0xFF1B1E26);
  static const Color slateDarkSurfaceLowest = Color(0xFF12141A);
  static const Color slateDarkSurfaceHigh = Color(0xFF2D323E);
  static const Color slateDarkPrimary = Color(0xFF5C7285);
  static const Color slateDarkSecondary = Color(0xFF9195F6);

  // --- NEBULA PALETTE ---
  static const Color nebulaDarkBackground = Color(0xFF0F0C29);
  static const Color nebulaDarkSurfaceLowest = Color(0xFF070515);
  static const Color nebulaDarkSurfaceHigh = Color(0xFF302B63);
  static const Color nebulaDarkPrimary = Color(
    0xFF8E2DE2,
  ); // Vibrant Violet for visibility
  static const Color nebulaDarkSecondary = Color(0xFFEE0979);

  // --- LIGHT BASE (Shared) ---
  static const Color lightBackground = Color(0xFFF8F9FF);
  static const Color lightSurfaceLowest = Color(0xFFEEF0FA);
  static const Color lightSurfaceHigh = Color(0xFFE1E2EC);
  static const Color lightOnSurface = Color(0xFF191C20);
  static const Color lightOnSurfaceVariant = Color(0xFF43474E);

  /// Memoised themes: rebuilding the app (e.g. switching screens or
  /// providers) no longer rebuilds `ThemeData` and re-resolves fonts.
  static final Map<(bool, PalettePreset), ThemeData> _themeCache = {};

  static ThemeData getTheme(bool isDark, PalettePreset preset) {
    return _themeCache.putIfAbsent((
      isDark,
      preset,
    ), () => _buildTheme(isDark, preset));
  }

  static ThemeData _buildTheme(bool isDark, PalettePreset preset) {
    final Color background;
    final Color surfaceLowest;
    final Color surfaceHigh;
    final Color primary;
    final Color secondary;
    final Color onSurface;
    final Color onSurfaceVariant;

    if (isDark) {
      onSurface = iconicOnSurface;
      onSurfaceVariant = iconicOnSurfaceVariant;
      switch (preset) {
        case PalettePreset.slate:
          background = slateDarkBackground;
          surfaceLowest = slateDarkSurfaceLowest;
          surfaceHigh = slateDarkSurfaceHigh;
          primary = slateDarkPrimary;
          secondary = slateDarkSecondary;
        case PalettePreset.nebula:
          background = nebulaDarkBackground;
          surfaceLowest = nebulaDarkSurfaceLowest;
          surfaceHigh = nebulaDarkSurfaceHigh;
          primary = nebulaDarkPrimary;
          secondary = nebulaDarkSecondary;
        case PalettePreset.iconic:
          background = iconicDarkBackground;
          surfaceLowest = iconicDarkSurfaceLowest;
          surfaceHigh = iconicDarkSurfaceHigh;
          primary = iconicDarkPrimary;
          secondary = iconicDarkSecondary;
      }
    } else {
      background = lightBackground;
      surfaceLowest = lightSurfaceLowest;
      surfaceHigh = lightSurfaceHigh;
      primary = iconicDarkPrimary; // Use iconic primary for light base
      secondary = iconicDarkSecondary;
      onSurface = lightOnSurface;
      onSurfaceVariant = lightOnSurfaceVariant;
    }

    final brightness = isDark ? Brightness.dark : Brightness.light;

    final textTheme = CosmicTypography.interTextTheme.copyWith(
      displayLarge: CosmicTypography.spaceGrotesk.copyWith(
        fontSize: 56,
        fontWeight: FontWeight.bold,
        color: onSurface,
      ),
      headlineMedium: CosmicTypography.spaceGrotesk.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      bodyLarge: CosmicTypography.inter.copyWith(
        fontSize: 18,
        color: onSurface,
      ),
      bodyMedium: CosmicTypography.inter.copyWith(
        fontSize: 16,
        color: onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      extensions: const [AppDesignTokens()],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        surface: background,
        onSurface: onSurface,
        surfaceContainerLowest: surfaceLowest,
        surfaceContainerHigh: surfaceHigh,
        outlineVariant: onSurfaceVariant.withValues(alpha: 0.15),
        error: const Color(0xFF93000A),
        onError: Colors.white,
        onSurfaceVariant: onSurfaceVariant,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        titleTextStyle: CosmicTypography.spaceGrotesk.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: onSurface,
        ),
      ),
    );
  }
}
