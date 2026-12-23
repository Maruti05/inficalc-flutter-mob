import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';

/// Shared text input with consistent borders, labels and fill colour.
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

    final radius = borderRadius ?? BorderRadius.circular(tokens.radiusMedium);
    final baseFamily = monospace
        ? CosmicTypography.robotoMono
        : CosmicTypography.inter;
    final effectiveStyle =
        style ??
        baseFamily.copyWith(fontSize: 15, color: colorScheme.onSurface);
    final labelStyle = CosmicTypography.inter.copyWith(
      fontSize: 12,
      color: colorScheme.onSurfaceVariant,
    );

    OutlineInputBorder outline(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      style: effectiveStyle,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      cursorColor: colorScheme.primary,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        errorText: errorText,
        helperText: helperText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        labelStyle: labelStyle,
        floatingLabelStyle: labelStyle.copyWith(color: colorScheme.primary),
        errorStyle: CosmicTypography.inter.copyWith(
          fontSize: 11,
          color: colorScheme.error,
        ),
        helperStyle: CosmicTypography.inter.copyWith(
          fontSize: 11,
          color: colorScheme.onSurfaceVariant,
        ),
        filled: filled,
        fillColor: fillColor ?? colorScheme.surfaceContainerLow,
        contentPadding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: outline(colorScheme.outlineVariant),
        enabledBorder: outline(colorScheme.outlineVariant),
        focusedBorder: outline(colorScheme.primary, 2),
        disabledBorder: outline(
          colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        errorBorder: outline(colorScheme.error),
        focusedErrorBorder: outline(colorScheme.error, 2),
      ),
    );
  }
}
