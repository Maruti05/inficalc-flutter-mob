import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/glass/glass_runtime.dart';
import '../../core/theme.dart';

/// Shared Liquid Glass text input backed by the package's [GlassTextField]
/// (native iOS-style input well, glass edit menu and text magnifier).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.helperText,
    this.style,
    this.focusNode,
    this.monospace = false,
    this.contentPadding,
    this.borderRadius,
    this.filled = true,
    this.fillColor,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final String? helperText;
  final TextStyle? style;
  final FocusNode? focusNode;
  final bool monospace;
  final EdgeInsetsGeometry? contentPadding;
  final BorderRadius? borderRadius;
  final bool filled;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = context.tokens;
    final runtime = context.glassRuntime;

    final radius = borderRadius ?? BorderRadius.circular(tokens.radiusMedium);
    final family = monospace
        ? CosmicTypography.robotoMono
        : CosmicTypography.inter;
    final effectiveStyle =
        style ?? family.copyWith(fontSize: 15, color: colorScheme.onSurface);

    final field = GlassTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: hintText ?? label,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textCapitalization: textCapitalization,
      textStyle: effectiveStyle,
      placeholderStyle: family.copyWith(
        fontSize: 14,
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      padding:
          contentPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shape: LiquidRoundedSuperellipse(borderRadius: radius.topLeft.x),
      quality: context.optionalControlQuality,
      // null lets the package inherit `solid` inside solid cards; on the page
      // platter it defaults to liquid glass. Battery mode forces solid.
      surfaceStyle: runtime.solidFallback ? GlassSurfaceStyle.solid : null,
      color: fillColor,
    );

    if (label == null && errorText == null && helperText == null) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label!,
              style: CosmicTypography.inter.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        field,
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              errorText!,
              style: CosmicTypography.inter.copyWith(
                fontSize: 11,
                color: colorScheme.error,
              ),
            ),
          ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              helperText!,
              style: CosmicTypography.inter.copyWith(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
