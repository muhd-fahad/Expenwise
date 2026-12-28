import 'package:material_ui/material_ui.dart';

import 'category_icon.dart';

class CategoryIconPicker extends StatelessWidget {
  final String selectedIcon;
  final int colorValue;
  final ValueChanged<String>? onChanged;

  const CategoryIconPicker({
    super.key,
    required this.selectedIcon,
    required this.colorValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedColor = Color(colorValue);

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: CategoryIcon.icons.entries.map((entry) {
        final isSelected = entry.key == selectedIcon;

        return Semantics(
          selected: isSelected,
          button: true,
          child: Tooltip(
            message: entry.key,
            child: Material(
              color: isSelected
                  ? selectedColor.withValues(alpha: 0.15)
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onChanged == null ? null : () => onChanged!(entry.key),
                child: SizedBox.square(
                  dimension: 52,
                  child: Icon(
                    entry.value,
                    color: isSelected
                        ? selectedColor
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
