import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/category.dart';

import '../category/category_icon.dart';

class TransactionCategoryPicker extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?>? onChanged;

  const TransactionCategoryPicker({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final validSelection = categories.any(
      (category) => category.id == selectedCategoryId,
    );

    return DropdownButtonFormField<String>(
      key: ValueKey(
        '$selectedCategoryId-'
        '${categories.map((item) => item.id).join(",")}',
      ),

      initialValue: validSelection ? selectedCategoryId : null,

      isExpanded: true,

      decoration: const InputDecoration(
        labelText: 'Category',
        border: OutlineInputBorder(),
      ),

      items: categories.map((category) {
        return DropdownMenuItem<String>(
          value: category.id,

          child: Row(
            children: [
              CategoryIcon(category: category, size: 32),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  category.isArchived
                      ? '${category.name} (Archived)'
                      : category.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),

      onChanged: categories.isEmpty ? null : onChanged,

      validator: (value) {
        if (value == null ||
            !categories.any((category) => category.id == value)) {
          return 'Select a category';
        }

        return null;
      },
    );
  }
}
