import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'device_stats_stub.dart' if (dart.library.io) 'device_stats_io.dart';

/// Hard runtime rendering capabilities + optional Android hardware profile.
///
/// No device-name or GPU-model allowlists are used. The profile combines the
/// renderer's shader support, refresh rate, CPU core count, memory class and
/// low-RAM/power-save signals, then the package's adaptive frame-time engine
/// takes over and adjusts quality under real raster pressure.
@immutable
class DeviceCapability {
  const DeviceCapability({
    required this.isWeb,
    required this.platform,
    required this.supportsShaderFilters,
    this.cpuCores = 8,
    this.totalMemoryMb,
    this.memoryClassMb,
    this.isLowRamDevice = false,
    this.isPowerSaveMode = false,
    this.refreshRateHz = 60.0,
    this.glEsVersion,
  });

  final bool isWeb;
  final TargetPlatform platform;
  final bool supportsShaderFilters;
  final int cpuCores;
  final int? totalMemoryMb;
  final int? memoryClassMb;
  final bool isLowRamDevice;
  final bool isPowerSaveMode;
  final double refreshRateHz;
  final String? glEsVersion;

  static const MethodChannel _channel = MethodChannel(
    'inficalc/device_profile',
  );

  static DeviceCapability? _cached;

  /// Cached startup probe, falling back to a synchronous Flutter-only probe.
  static DeviceCapability get current => _cached ?? detectSync();

  /// Synchronous capability probe using only Flutter/Dart APIs.
  static DeviceCapability detectSync() {
    var cores = 8;
    try {
      cores = deviceProcessorCount;
    } catch (_) {
      cores = 8;
    }
    final hz =
        WidgetsBinding
            .instance
            .platformDispatcher
            .implicitView
            ?.display
            .refreshRate ??
        60.0;
    return DeviceCapability(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
      supportsShaderFilters: ui.ImageFilter.isShaderFilterSupported,
      cpuCores: cores,
      refreshRateHz: hz.isFinite && hz > 0 ? hz : 60.0,
    );
  }

  /// Full startup probe. Android additionally reports low-RAM, total memory,
  /// memory class, CPU cores and power-save state through a tiny platform
  /// channel; other platforms and failures degrade gracefully to [detectSync].
  static Future<DeviceCapability> probe() async {
    final base = detectSync();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _cached = base;
      return base;
    }
    try {
      final profile = await _channel
          .invokeMapMethod<String, Object?>('getDeviceProfile')
          .timeout(const Duration(milliseconds: 600));
      if (profile != null) {
        final cores =
            (profile['availableProcessors'] as num?)?.toInt() ?? base.cpuCores;
        _cached = DeviceCapability(
          isWeb: false,
          platform: base.platform,
          supportsShaderFilters: base.supportsShaderFilters,
          cpuCores: cores > 0 ? cores : base.cpuCores,
          totalMemoryMb: (profile['totalMemMb'] as num?)?.toInt(),
          memoryClassMb: (profile['memoryClassMb'] as num?)?.toInt(),
          isLowRamDevice: profile['isLowRamDevice'] == true,
          isPowerSaveMode: profile['isPowerSaveMode'] == true,
          refreshRateHz: base.refreshRateHz,
          glEsVersion: profile['glEsVersion'] as String?,
        );
        return _cached!;
      }
    } catch (error) {
      debugPrint('DeviceCapability: platform probe unavailable: $error');
    }
    _cached = base;
    return base;
  }

  @visibleForTesting
  static set cacheForTest(DeviceCapability? value) {
    _cached = value;
  }

  bool get supportsPremiumRefraction =>
      !isWeb &&
      supportsShaderFilters &&
      platform != TargetPlatform.windows &&
      platform != TargetPlatform.linux;

  bool get isMemoryConstrained =>
      isLowRamDevice ||
      (totalMemoryMb != null && totalMemoryMb! <= 2048) ||
      (memoryClassMb != null && memoryClassMb! <= 128);

  bool get isCpuConstrained =>
      cpuCores <= 4 && (totalMemoryMb == null || totalMemoryMb! <= 4096);

  GlassPerformanceTier get performanceTier {
    if (isWeb ||
        !supportsShaderFilters ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux ||
        isPowerSaveMode ||
        isMemoryConstrained) {
      return GlassPerformanceTier.constrained;
    }
    if (isCpuConstrained ||
        (totalMemoryMb != null && totalMemoryMb! <= 4096) ||
        (memoryClassMb != null && memoryClassMb! <= 256)) {
      return GlassPerformanceTier.balanced;
    }
    return GlassPerformanceTier.high;
  }
}

enum GlassPerformanceTier { constrained, balanced, high }
