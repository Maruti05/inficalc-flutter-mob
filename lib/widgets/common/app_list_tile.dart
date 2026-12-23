import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';
import 'app_surface.dart';

/// Shared settings/list tile card.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    this.leadingIcon,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
  });

  final IconData? leadingIcon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    return AppSurface(
      variant: AppSurfaceVariant.panel,
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin ?? const EdgeInsets.only(bottom: AppSpacing.md),
      borderRadius: borderRadius ?? BorderRadius.circular(tokens.radiusLarge),
      color: backgroundColor,
      onTap: onTap,
      child: Row(
        children: [
          if (leading != null)
            leading!
          else if (leadingIcon != null)
            Icon(leadingIcon, color: colorScheme.primary),
          if (leading != null || leadingIcon != null)
            const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: CosmicTypography.inter.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: CosmicTypography.inter.copyWith(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
