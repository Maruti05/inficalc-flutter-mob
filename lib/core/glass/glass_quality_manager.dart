import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass_config.dart';
import 'glass_diagnostics.dart';

/// Owns the user's selected glass quality preference and translates it into
/// the package's [GlassAdaptiveScopeConfig].
class GlassQualityManager extends ChangeNotifier {
  static const String _preferenceKey = 'glassQualityPreference';

  GlassQualityPreference _preference = GlassQualityPreference.automatic;
  SharedPreferencesWithCache? _prefs;
  GlassDiagnostics? _diagnostics;

  GlassQualityPreference get preference => _preference;

  void setDiagnostics(GlassDiagnostics diagnostics) {
    _diagnostics = diagnostics;
  }

  Future<void> init() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_preferenceKey},
        ),
      );
      updateFromPrefsIndex(_prefs?.getInt(_preferenceKey));
    } catch (error) {
      debugPrint('GlassQualityManager: failed to load preference: $error');
    }
  }

  /// Applies a preference at runtime (no app restart, state preserved).
  void setPreference(GlassQualityPreference value) {
    if (_preference == value) return;
    _preference = value;
    final prefs = _prefs;
    if (prefs != null) {
      prefs.setInt(_preferenceKey, value.index);
    }
    notifyListeners();
  }

  void updateFromPrefsIndex(int? index) {
    if (index == null) return;
    final clamped = index.clamp(0, GlassQualityPreference.values.length - 1);
    _preference = GlassQualityPreference.values[clamped];
  }

  int get preferenceIndex => _preference.index;

  GlassQualityConfig get config =>
      GlassQualityConfig.forPreference(_preference);

  @visibleForTesting
  GlassQualityPreference get preferenceForTest => _preference;

  GlassDiagnostics? get diagnostics => _diagnostics;
}
