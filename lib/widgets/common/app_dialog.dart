import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';
import 'app_button.dart';
import 'app_surface.dart';

/// Action descriptor shared by [AppDialog].
class AppDialogAction {
  const AppDialogAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDestructive;
}

/// Central dialog presentation: uses the package's native iOS alert platter
/// ([GlassDialog]) in glass mode and an opaque [AppDialogSurface] in the
/// Level 4 solid / battery-saver fallback.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.actions,
    this.title,
    this.message,
    this.content,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final List<AppDialogAction> actions;

  static Future<T?> show<T>({
    required BuildContext context,
    required List<AppDialogAction> actions,
    String? title,
    String? message,
    Widget? content,
    bool barrierDismissible = false,
  }) {
    if (context.isSolidRendering) {
      return showDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (_) => AppDialog(
          title: title,
          message: message,
          content: content,
          actions: actions,
        ),
      );
    }
    final runtime = context.glassRuntime;
    return GlassDialog.show<T>(
      context: context,
      title: title,
      message: message,
      content: content,
      quality: runtime.effectiveQuality,
      barrierDismissible: barrierDismissible,
      actions: [
        for (final action in actions)
          GlassDialogAction(
            label: action.label,
            onPressed: action.onPressed,
            isPrimary: action.isPrimary,
            isDestructive: action.isDestructive,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!context.isSolidRendering) {
      return GlassDialog(
        title: title,
        message: message,
        content: content,
        quality: context.glassRuntime.effectiveQuality,
        actions: [
          for (final action in actions)
            GlassDialogAction(
              label: action.label,
              onPressed: action.onPressed,
              isPrimary: action.isPrimary,
              isDestructive: action.isDestructive,
            ),
        ],
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: AppDialogSurface(
          padding: const EdgeInsets.all(22),
          margin: EdgeInsets.zero,
          radius: 22,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: CosmicTypography.spaceGrotesk.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              if (message != null) ...[
                if (title != null) const SizedBox(height: 10),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 13,
                    height: 1.35,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (content != null) ...[
                const SizedBox(height: 10),
                DefaultTextStyle.merge(
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  child: content!,
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: actions[i].label,
                        size: AppButtonSize.small,
                        expanded: true,
                        variant: actions[i].isDestructive
                            ? AppButtonVariant.danger
                            : actions[i].isPrimary
                            ? AppButtonVariant.primary
                            : AppButtonVariant.neutral,
                        onPressed: actions[i].onPressed,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
