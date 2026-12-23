import 'dart:async';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../core/glass/glass_runtime.dart';
import '../core/theme.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/app_surface.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;
  bool _motionChecked = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );
    _controller.forward();

    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/main');
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_motionChecked) {
      _motionChecked = true;
      // Flutter 3.50+ exposes reduceMotion; honour it by skipping the
      // entrance animation entirely.
      if (MediaQuery.reduceMotionOf(context) ||
          MediaQuery.disableAnimationsOf(context) ||
          context.glassRuntime.solidFallback) {
        _controller.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return GlassScaffold(
      background: const AppBackground(),
      backgroundColor: colorScheme.surface,
      contentAwareBrightness: false,
      edgeFade: false,
      body: Stack(
        children: [
          // Background ambient glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: RepaintBoundary(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppSurface(
                        variant: AppSurfaceVariant.plain,
                        width: 140,
                        height: 140,
                        padding: const EdgeInsets.all(4),
                        borderRadius: BorderRadius.circular(36),
                        gradient: LinearGradient(
                          colors: [primary, primary.withValues(alpha: 0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 2,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            fit: BoxFit.cover,
                            // Flutter 3.50: decode & cache at logical display
                            // size scaled by devicePixelRatio.
                            cacheWidth: 140,
                            cacheHeight: 140,
                            useLogicalCacheSize: true,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: primary,
                                  child: const Icon(
                                    Icons.calculate,
                                    size: 70,
                                    color: Colors.white,
                                  ),
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                      Text(
                        'InfiCalc',
                        style: CosmicTypography.spaceGrotesk.copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'COSMIC PRECISION',
                        style: CosmicTypography.inter.copyWith(
                          fontSize: 12,
                          letterSpacing: 6,
                          fontWeight: FontWeight.bold,
                          color: onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
