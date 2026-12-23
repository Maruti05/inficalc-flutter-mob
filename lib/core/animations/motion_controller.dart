import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../glass/glass_physics.dart';

/// Drives a [SpringSimulation] on a regular [AnimationController] and reports
/// normalized spring progress in `[0, 1]` (with slight overshoot allowed).
///
/// Used where the package does not provide motion — e.g. result number morph
/// and mode toggle settle — while keeping rapid interrupted interactions
/// smooth (a new target restarts from the current value & velocity).
class SpringMotionController {
  SpringMotionController({required TickerProvider vsync})
    : _controller = AnimationController.unbounded(vsync: vsync) {
    _controller.addListener(() {
      if (!_controller.isAnimating) return;
      if (_onTick != null) _onTick!();
    });
  }

  final AnimationController _controller;
  VoidCallback? _onTick;

  double get value => _controller.value;
  double get velocity => _controller.velocity;
  bool get isAnimating => _controller.isAnimating;

  void attach(VoidCallback onTick) => _onTick = onTick;

  /// Animates from current value to [target] using [spring].
  void animateTo(
    double target, {
    SpringDescription spring = GlassSprings.settle,
    double? from,
    double? velocity,
  }) {
    if (from != null) {
      _controller.value = from;
    }
    final simulation = SpringSimulation(
      spring,
      _controller.value,
      target,
      velocity ?? _controller.velocity,
      tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
    );
    _controller.animateWith(simulation);
  }

  void stop() => _controller.stop();
  void setValue(double value) => _controller.value = value;
  void dispose() => _controller.dispose();
}
