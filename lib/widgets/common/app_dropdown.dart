import 'package:material_ui/material_ui.dart';

import '../../core/design/app_design_tokens.dart';
import '../../core/theme.dart';

/// Shared styled dropdown selector.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    this.onChanged,
    this.style,
    this.iconColor,
    this.iconSize = 18,
    this.dropdownColor,
    this.isDense = true,
  });

  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T>? onChanged;
  final TextStyle? style;
  final Color? iconColor;
  final double iconSize;
  final Color? dropdownColor;
  final bool isDense;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    return DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isDense: isDense,
        icon: Icon(
          Icons.arrow_drop_down,
          color: iconColor ?? colorScheme.onSurfaceVariant,
          size: iconSize,
        ),
        dropdownColor: dropdownColor ?? colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        style:
            style ??
            CosmicTypography.inter.copyWith(
              fontSize: 13,
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
        onChanged: onChanged == null
            ? null
            : (T? newValue) {
                if (newValue != null) onChanged!(newValue);
              },
        items: [
          for (final item in items)
            DropdownMenuItem<T>(
              value: item,
              child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
    );
  }
}
