import 'package:flutter/scheduler.dart';

/// Lightweight application-level frame cost monitor.
///
/// Active only in debug/profile builds (zero overhead in release); the
/// package's [GlassPerformanceMonitor] / [GlassAdaptiveScope] remain the
/// authority for automatic quality selection. This class provides app-level
/// diagnostics values that can be displayed in Settings.
class RenderingMonitor {
  RenderingMonitor._();

  static final RenderingMonitor instance = RenderingMonitor._();

  bool _running = false;
  final List<FrameTiming> _samples = [];
  static const int _maxSamples = 120;

  double? _avgBuildMs;
  double? _avgRasterMs;
  double? _p95RasterMs;

  double? get avgBuildMs => _avgBuildMs;
  double? get avgRasterMs => _avgRasterMs;
  double? get p95RasterMs => _p95RasterMs;
  int get sampleCount => _samples.length;

  void start() {
    if (_running) return;
    _running = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_running) return;
    _running = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _samples.add(timing);
      if (_samples.length > _maxSamples) {
        _samples.removeAt(0);
      }
    }
    if (_samples.isEmpty) return;

    double build = 0;
    double raster = 0;
    final rasterValues = <double>[];
    for (final sample in _samples) {
      build += sample.buildDuration.inMicroseconds / 1000.0;
      final r = sample.rasterDuration.inMicroseconds / 1000.0;
      raster += r;
      rasterValues.add(r);
    }
    rasterValues.sort();
    final index = ((rasterValues.length - 1) * 0.95).round();
    _avgBuildMs = build / _samples.length;
    _avgRasterMs = raster / _samples.length;
    _p95RasterMs = rasterValues[index];
  }

  void reset() {
    _samples.clear();
    _avgBuildMs = null;
    _avgRasterMs = null;
    _p95RasterMs = null;
  }
}
