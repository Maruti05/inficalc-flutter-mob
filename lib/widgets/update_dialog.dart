import 'package:material_ui/material_ui.dart';

import '../core/design/app_design_tokens.dart';
import '../core/theme.dart';
import '../services/update_service.dart';
import 'common/app_button.dart';
import 'common/app_choice.dart';
import 'common/app_snack_bar.dart';
import 'common/app_surface.dart';

/// A premium glassmorphism update dialog that matches the Cosmic Precision
/// design language. Shows when a new version is available on Google Play.
class UpdateDialog extends StatefulWidget {
  final UpdateService updateService;

  const UpdateDialog({super.key, required this.updateService});

  /// Shows the update dialog as a modal.
  static Future<void> show(BuildContext context, UpdateService service) {
    final reduceMotion =
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Update Dialog',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) =>
          UpdateDialog(updateService: service),
      transitionBuilder: (context, anim1, anim2, child) {
        if (reduceMotion) return child;
        final curvedAnim = CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutBack,
        );
        return ScaleTransition(
          scale: curvedAnim,
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  bool _isUpdating = false;
  bool _motionChecked = false;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_motionChecked) {
      _motionChecked = true;
      if (MediaQuery.reduceMotionOf(context) ||
          MediaQuery.disableAnimationsOf(context)) {
        _shimmerController.value = 0.5;
      } else {
        _shimmerController.repeat();
      }
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _onUpdateNow() async {
    setState(() => _isUpdating = true);

    if (widget.updateService.immediateUpdateAllowed) {
      await widget.updateService.performImmediateUpdate();
    } else if (widget.updateService.flexibleUpdateAllowed) {
      await widget.updateService.startFlexibleUpdate();
      // After flexible download, prompt to install
      if (mounted) {
        AppSnackBar.show(
          context,
          'Update downloaded! Restarting...',
          tone: AppSnackBarTone.primary,
          duration: const Duration(seconds: 4),
          actionLabel: 'INSTALL',
          onAction: () {
            widget.updateService.completeFlexibleUpdate();
          },
        );
        Navigator.of(context).pop();
      }
    }

    if (mounted) setState(() => _isUpdating = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final staleness = widget.updateService.updateStaleness;

    return AppDialogSurface(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      radius: 28,
      blurSigma: 24,
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.15),
          blurRadius: 40,
          spreadRadius: 4,
          offset: const Offset(0, 12),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- Animated Icon ---
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _shimmerController,
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111319) : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  size: 32,
                  color: primary,
                ),
              ),
              builder: (context, child) {
                return Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      startAngle: 0,
                      endAngle: 6.28,
                      transform: GradientRotation(
                        _shimmerController.value * 6.28,
                      ),
                      colors: [
                        primary,
                        primary.withValues(alpha: 0.3),
                        colorScheme.secondary,
                        primary.withValues(alpha: 0.3),
                        primary,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: child,
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // --- Title ---
          Text(
            'New Update Available',
            style: CosmicTypography.spaceGrotesk.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // --- Subtitle ---
          Text(
            'A newer version of InfiCalc is available on Google Play with improvements and new features.',
            textAlign: TextAlign.center,
            style: CosmicTypography.inter.copyWith(
              fontSize: 14,
              height: 1.5,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // --- Staleness badge ---
          if (staleness != null && staleness > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AppBadge(
                label: 'Released $staleness day(s) ago',
                color: primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
            ),

          const SizedBox(height: 28),

          // --- Update Button ---
          AppButton(
            label: 'UPDATE NOW',
            variant: AppButtonVariant.prominent,
            size: AppButtonSize.large,
            expanded: true,
            isLoading: _isUpdating,
            textStyle: CosmicTypography.spaceGrotesk.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
            onPressed: _isUpdating ? null : _onUpdateNow,
          ),

          const SizedBox(height: AppSpacing.md),

          // --- Later Button ---
          AppButton(
            label: 'LATER',
            variant: AppButtonVariant.ghost,
            foregroundColor: isDark ? Colors.white38 : Colors.black38,
            textStyle: CosmicTypography.inter.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
