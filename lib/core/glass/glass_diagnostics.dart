import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Records adaptive-quality transitions and provides lightweight diagnostics
/// for the Settings screen. Cheap: only updates on quality-change events.
class GlassDiagnostics extends ChangeNotifier {
  GlassQuality? _effectiveQuality;
  final List<GlassAdaptiveDiagnostic> _history = [];

  GlassQuality? get effectiveQuality => _effectiveQuality;
  List<GlassAdaptiveDiagnostic> get history => List.unmodifiable(_history);
  GlassAdaptiveDiagnostic? get latest =>
      _history.isEmpty ? null : _history.last;

  void record(GlassQuality quality) {
    if (_effectiveQuality == quality) return;
    _effectiveQuality = quality;
    notifyListeners();
  }

  void recordDiagnostic(GlassAdaptiveDiagnostic diagnostic) {
    _history.add(diagnostic);
    if (_history.length > 20) {
      _history.removeAt(0);
    }
    _effectiveQuality = diagnostic.to;
    notifyListeners();
  }
}
