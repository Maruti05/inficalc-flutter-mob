import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:inficalc/core/glass/glass_quality_manager.dart';
import 'package:inficalc/core/glass/glass_config.dart';
import 'package:inficalc/core/glass/glass_runtime.dart';
import 'package:inficalc/main.dart' as app;
import 'package:inficalc/widgets/common/app_bottom_navigation_bar.dart';

/// Scripted frame-timing benchmark for keypad, tab and Science navigation.
///
/// Frame costs come from the engine's [FrameTiming] callbacks, so the numbers
/// reflect real build and raster work for the scripted interactions.
///
/// Run on a profile build:
/// flutter drive --profile --driver=test_driver/perf_driver.dart \
///   --target=integration_test/navigation_perf_test.dart -d DEVICE_ID
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final binding = IntegrationTestWidgetsFlutterBinding.instance;
  final frames = <FrameTiming>[];

  void collect(List<FrameTiming> timings) => frames.addAll(timings);

  testWidgets('keypad, tab and science popover frame timings', (tester) async {
    SchedulerBinding.instance.addTimingsCallback(collect);
    // The package's profile-only budget monitor reports over-budget frames as
    // errors. Those are expected here; the frame timings below are the data.
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('performance budget')) return;
      previousOnError?.call(details);
    };
    // 0 automatic, 1 premium, 2 standard, 3 minimal, 4 battery (solid).
    const pref = int.fromEnvironment('GLASS_PREF', defaultValue: 0);
    app.main();
    await _advance(tester, const Duration(seconds: 4));
    final quality = Provider.of<GlassQualityManager>(
      tester.element(find.byType(AppBottomNavigationBar)),
      listen: false,
    );
    quality.setPreference(GlassQualityPreference.values[pref]);
    await _advance(tester, const Duration(seconds: 2));

    final runtime = tester
        .element(find.byType(AppBottomNavigationBar))
        .glassRuntime;
    final report = <String, Object>{
      'preference': pref,
      'solidFallback': runtime.solidFallback,
      'effectiveQuality': runtime.effectiveQuality?.name ?? 'none',
      'controlQuality': runtime.controlQuality.name,
    };

    frames.clear();
    for (var i = 0; i < 20; i++) {
      await tester.tap(find.text('5').first);
      await _advance(tester, const Duration(milliseconds: 60));
      await tester.tap(find.text('+').first);
      await _advance(tester, const Duration(milliseconds: 60));
    }
    report['keypad'] = _summarize(frames);

    frames.clear();
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.byIcon(Icons.swap_horiz_outlined).last);
      await _advance(tester, const Duration(milliseconds: 900));
      await tester.tap(find.byIcon(Icons.calculate_outlined).last);
      await _advance(tester, const Duration(milliseconds: 900));
    }
    report['tabs'] = _summarize(frames);

    frames.clear();
    try {
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byIcon(Icons.science_outlined).first);
        await _advance(tester, const Duration(milliseconds: 800));
        await tester.tap(find.text('Physics').last);
        await _advance(tester, const Duration(milliseconds: 900));
        await tester.tap(find.byIcon(Icons.calculate_outlined).last);
        await _advance(tester, const Duration(milliseconds: 900));
      }
    } catch (error) {
      report['scienceError'] = error.toString().split('\n').first;
    }
    report['science'] = _summarize(frames);

    SchedulerBinding.instance.removeTimingsCallback(collect);
    binding.reportData = report;
  });
}

Future<void> _advance(WidgetTester tester, Duration duration) async {
  var elapsed = Duration.zero;
  const step = Duration(milliseconds: 16);
  while (elapsed < duration) {
    await tester.pump(step);
    elapsed += step;
  }
}

Map<String, Object> _summarize(List<FrameTiming> timings) {
  if (timings.isEmpty) {
    return {'frame_count': 0};
  }
  final build =
      timings.map((t) => t.buildDuration.inMicroseconds / 1000.0).toList()
        ..sort();
  final raster =
      timings.map((t) => t.rasterDuration.inMicroseconds / 1000.0).toList()
        ..sort();
  double avg(List<double> v) => v.reduce((a, b) => a + b) / v.length;
  double p90(List<double> v) => v[((v.length - 1) * 0.9).round()];
  final janky = timings.where((t) {
    final b = t.buildDuration.inMicroseconds / 1000.0;
    final r = t.rasterDuration.inMicroseconds / 1000.0;
    return b > 16.7 || r > 16.7;
  }).length;
  return {
    'frame_count': timings.length,
    'avg_build_ms': double.parse(avg(build).toStringAsFixed(2)),
    'avg_raster_ms': double.parse(avg(raster).toStringAsFixed(2)),
    'p90_build_ms': double.parse(p90(build).toStringAsFixed(2)),
    'p90_raster_ms': double.parse(p90(raster).toStringAsFixed(2)),
    'janky_frames': janky,
  };
}
