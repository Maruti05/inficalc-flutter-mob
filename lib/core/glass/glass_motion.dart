import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_runtime.dart';

/// Touch-responsive dynamic lighting for specular glass highlights.
///
/// Uses [GlassMotionScope] from the package with a throttled angle stream
/// derived from pointer position. There is no sensor usage and no timer at
/// rest — light only moves while the user interacts. Disabled entirely under
/// reduced motion and solid fallback.
class GlassLightingScope extends StatefulWidget {
  const GlassLightingScope({super.key, required this.child});

  final Widget child;

  @override
  State<GlassLightingScope> createState() => _GlassLightingScopeState();
}

class _GlassLightingScopeState extends State<GlassLightingScope> {
  final StreamController<double> _controller =
      StreamController<double>.broadcast();
  Duration? _lastEmit;
  double _lastAngle = GlassDefaults.lightAngle;

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  void _update(PointerEvent event, Size size, bool enabled) {
    if (!enabled || size.isEmpty) return;
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (_lastEmit != null &&
        now - _lastEmit! < const Duration(milliseconds: 70)) {
      return;
    }
    final center = Offset(size.width / 2, size.height / 2);
    final delta = event.localPosition - center;
    if (delta.distanceSquared < 100) return;
    final angle = math.atan2(delta.dy, delta.dx);
    _lastEmit = now;
    if ((angle - _lastAngle).abs() < 0.03) return;
    _lastAngle = angle;
    if (!_controller.isClosed) {
      _controller.add(angle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final runtime = context.glassRuntime;
    final enabled =
        !runtime.reduceMotion &&
        !runtime.solidFallback &&
        runtime.performance.enableDynamicLighting;
    if (!enabled) return widget.child;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _update(e, size, enabled),
          onPointerMove: (e) => _update(e, size, enabled),
          child: GlassMotionScope(
            lightAngle: _controller.stream,
            child: widget.child,
          ),
        );
      },
    );
  }
}
