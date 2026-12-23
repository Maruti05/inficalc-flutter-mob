import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum InterfaceMode { light, dark, auto }

enum PalettePreset { iconic, slate, nebula }

enum NumberNotation { standard, scientific }

enum HapticIntensity { low, medium, high }

class ThemeProvider with ChangeNotifier {
  // ================== STATE ==================
  PalettePreset _palette = PalettePreset.iconic;
  InterfaceMode _mode = InterfaceMode.dark;
  double _displayScale = 1.0;

  int _decimalPrecision = 2;
  bool _isDegreeMode = true;
  NumberNotation _numberNotation = NumberNotation.standard;

  bool _hapticFeedback = true;
  HapticIntensity _hapticIntensity = HapticIntensity.medium;
  bool _clickSounds = false;

  bool _autoSaveHistory = true;

  // ================== INTERNAL ==================
  /// Keys persisted by this provider. Supplying an explicit allow-list to
  /// [SharedPreferencesWithCache] avoids loading unrelated preferences and
  /// keeps reads synchronous after initialization.
  static const Set<String> _preferenceKeys = {
    'palette',
    'interfaceMode',
    'displayScale',
    'decimalPrecision',
    'isDegreeMode',
    'numberNotation',
    'hapticFeedback',
    'hapticIntensity',
    'clickSounds',
    'autoSaveHistory',
  };

  SharedPreferencesWithCache? _prefs;
  bool _isInitialized = false;
  Timer? _debounce;
  String? _pendingKey;
  Object? _pendingValue;

  // ================== GETTERS ==================
  PalettePreset get palette => _palette;
  InterfaceMode get interfaceMode => _mode;
  double get displayScale => _displayScale;

  int get decimalPrecision => _decimalPrecision;
  bool get isDegreeMode => _isDegreeMode;
  NumberNotation get numberNotation => _numberNotation;

  bool get hapticFeedback => _hapticFeedback;
  HapticIntensity get hapticIntensity => _hapticIntensity;
  bool get clickSounds => _clickSounds;

  bool get autoSaveHistory => _autoSaveHistory;
  bool get isInitialized => _isInitialized;

  // ================== INITIALIZATION ==================
  /// Loads persisted settings. Await this before `runApp` so the first frame
  /// already uses the user's saved theme (no startup theme flash).
  Future<void> init() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: _preferenceKeys,
        ),
      );
      _loadSettings();
    } catch (error) {
      debugPrint('ThemeProvider: failed to load preferences: $error');
    }
    _isInitialized = true;
    notifyListeners();
  }

  // ================== LOAD ==================
  void _loadSettings() {
    final prefs = _prefs;
    if (prefs == null) return;

    _palette =
        PalettePreset.values[(prefs.getInt('palette') ?? 0).clamp(
          0,
          PalettePreset.values.length - 1,
        )];

    _mode =
        InterfaceMode.values[(prefs.getInt('interfaceMode') ?? 1).clamp(
          0,
          InterfaceMode.values.length - 1,
        )];

    _displayScale = prefs.getDouble('displayScale') ?? 1.0;
    _decimalPrecision = prefs.getInt('decimalPrecision') ?? 2;
    _isDegreeMode = prefs.getBool('isDegreeMode') ?? true;

    _numberNotation =
        NumberNotation.values[(prefs.getInt('numberNotation') ?? 0).clamp(
          0,
          NumberNotation.values.length - 1,
        )];

    _hapticFeedback = prefs.getBool('hapticFeedback') ?? true;

    _hapticIntensity =
        HapticIntensity.values[(prefs.getInt('hapticIntensity') ?? 1).clamp(
          0,
          HapticIntensity.values.length - 1,
        )];

    _clickSounds = prefs.getBool('clickSounds') ?? false;
    _autoSaveHistory = prefs.getBool('autoSaveHistory') ?? true;
  }

  // ================== SAVE HELPERS ==================
  void _save(String key, Object value) {
    final prefs = _prefs;
    if (prefs == null) return;

    final Future<void> write = switch (value) {
      int v => prefs.setInt(key, v),
      double v => prefs.setDouble(key, v),
      bool v => prefs.setBool(key, v),
      String v => prefs.setString(key, v),
      _ => Future<void>.value(),
    };
    unawaited(write);
  }

  void _debouncedSave(String key, Object value) {
    _debounce?.cancel();
    _pendingKey = key;
    _pendingValue = value;
    _debounce = Timer(const Duration(milliseconds: 300), _flushPendingSave);
  }

  void _flushPendingSave() {
    final key = _pendingKey;
    final value = _pendingValue;
    _pendingKey = null;
    _pendingValue = null;
    if (key != null && value != null) {
      _save(key, value);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _flushPendingSave();
    super.dispose();
  }

  // ================== SETTERS ==================
  void setPalette(PalettePreset palette) {
    if (_palette == palette) return;

    _palette = palette;
    _save('palette', palette.index);
    notifyListeners();
  }

  void setInterfaceMode(InterfaceMode mode) {
    if (_mode == mode) return;

    _mode = mode;
    _save('interfaceMode', mode.index);
    notifyListeners();
  }

  void setDisplayScale(double scale) {
    if (_displayScale == scale) return;

    _displayScale = scale;
    notifyListeners();
    _debouncedSave('displayScale', scale);
  }

  void setDecimalPrecision(int precision) {
    final newValue = precision.clamp(0, 10);
    if (_decimalPrecision == newValue) return;

    _decimalPrecision = newValue;
    _save('decimalPrecision', newValue);
    notifyListeners();
  }

  void toggleTrigBase() {
    _isDegreeMode = !_isDegreeMode;
    _save('isDegreeMode', _isDegreeMode);
    notifyListeners();
  }

  void setDegreeMode(bool isDegree) {
    if (_isDegreeMode == isDegree) return;
    _isDegreeMode = isDegree;
    _save('isDegreeMode', isDegree);
    notifyListeners();
  }

  void setNumberNotation(NumberNotation notation) {
    if (_numberNotation == notation) return;

    _numberNotation = notation;
    _save('numberNotation', notation.index);
    notifyListeners();
  }

  void toggleHapticFeedback() {
    _hapticFeedback = !_hapticFeedback;
    _save('hapticFeedback', _hapticFeedback);
    notifyListeners();
  }

  void setHapticIntensity(HapticIntensity intensity) {
    if (_hapticIntensity == intensity) return;

    _hapticIntensity = intensity;
    _save('hapticIntensity', intensity.index);
    notifyListeners();
  }

  void toggleClickSounds() {
    _clickSounds = !_clickSounds;
    _save('clickSounds', _clickSounds);
    notifyListeners();
  }

  void toggleAutoSaveHistory() {
    _autoSaveHistory = !_autoSaveHistory;
    _save('autoSaveHistory', _autoSaveHistory);
    notifyListeners();
  }

  // ================== BATCH UPDATE ==================
  void updateSettings(void Function() updates) {
    updates();
    notifyListeners();
  }
}
