import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

enum AppSnackBarTone { surface, primary, danger }

/// Centralised Liquid Glass toast/feedback helper backed by [GlassToast].
class AppSnackBar {
  const AppSnackBar._();

  static VoidCallback? _lastDismiss;

  static void hide(BuildContext context) {
    _lastDismiss?.call();
    _lastDismiss = null;
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  }

  static VoidCallback show(
    BuildContext context,
    String message, {
    IconData? leadingIcon,
    AppSnackBarTone tone = AppSnackBarTone.surface,
    Duration duration = const Duration(seconds: 2),
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 12,
    ),
    double radius = 14,
    String? actionLabel,
    VoidCallback? onAction,
    Color? actionTextColor,
    double fontSize = 12,
  }) {
    if (context.isSolidRendering) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return () {};
      final colorScheme = Theme.of(context).colorScheme;
      final effectiveDuration = duration == Duration.zero
          ? const Duration(days: 1)
          : duration;
      late VoidCallback dismiss;
      final controller = messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: colorScheme.inverseSurface,
          duration: effectiveDuration,
          margin: margin,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          content: Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(
                  leadingIcon,
                  size: 18,
                  color: colorScheme.onInverseSurface,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  message,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onInverseSurface,
                  ),
                ),
              ),
            ],
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: actionTextColor ?? colorScheme.primaryContainer,
                  onPressed: () {
                    dismiss();
                    onAction?.call();
                  },
                ),
        ),
      );
      dismiss = () {
        controller.close();
        _lastDismiss = null;
      };
      _lastDismiss = dismiss;
      return dismiss;
    }

    final type = switch (tone) {
      AppSnackBarTone.surface => GlassToastType.neutral,
      AppSnackBarTone.primary => GlassToastType.info,
      AppSnackBarTone.danger => GlassToastType.error,
    };

    late VoidCallback dismiss;
    GlassToastAction? action;
    if (actionLabel != null) {
      action = GlassToastAction(
        label: actionLabel,
        onPressed: () {
          dismiss();
          onAction?.call();
        },
      );
    }

    dismiss = GlassToast.show(
      context,
      message: message,
      icon: leadingIcon != null ? Icon(leadingIcon, size: 18) : null,
      type: type,
      position: GlassToastPosition.bottom,
      duration: duration == Duration.zero ? const Duration(days: 1) : duration,
      action: action,
      dismissible: true,
      quality: context.glassRuntime.effectiveQuality,
    );
    _lastDismiss = dismiss;
    return dismiss;
  }
}
