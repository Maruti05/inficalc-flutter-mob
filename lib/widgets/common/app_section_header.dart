import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';

/// Uppercase eyebrow/section label shared by settings and science screens.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(
    this.title, {
    super.key,
    this.color,
    this.padding,
    this.uppercase = true,
    this.fontSize = 11,
    this.letterSpacing = 2,
  });

  final String title;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final bool uppercase;
  final double fontSize;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: AppSpacing.lg, left: 4),
      child: Text(
        uppercase ? title.toUpperCase() : title,
        style: CosmicTypography.inter.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: letterSpacing,
          color: color ?? colorScheme.primary,
        ),
      ),
    );
  }
}
