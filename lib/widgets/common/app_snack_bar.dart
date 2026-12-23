import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

enum AppSnackBarTone { surface, primary, danger }

/// Centralised snackbar helper so every screen shares the same layout,
/// margins, shape, typography and accessibility behaviour.
class AppSnackBar {
  const AppSnackBar._();

  static void hide(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  static void show(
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final Color background;
    final Color foreground;
    switch (tone) {
      case AppSnackBarTone.surface:
        background = isDark ? colorScheme.surfaceContainerHigh : Colors.white;
        foreground = isDark ? Colors.white : Colors.black87;
      case AppSnackBarTone.primary:
        background = colorScheme.primary;
        foreground = colorScheme.onPrimary;
      case AppSnackBarTone.danger:
        background = colorScheme.error;
        foreground = colorScheme.onError;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                color: tone == AppSnackBarTone.surface
                    ? colorScheme.primary
                    : foreground,
                size: 18,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                message,
                style: CosmicTypography.inter.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: duration,
        backgroundColor: background,
        elevation: 8,
        margin: margin,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor:
                    actionTextColor ??
                    (tone == AppSnackBarTone.surface
                        ? Colors.redAccent
                        : foreground),
                onPressed: onAction ?? () {},
              ),
      ),
    );
  }
}
