import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/enums/transaction_type.dart';

import '../../providers/category_provider.dart';

import '../../widgets/category/category_icon.dart';
import '../../widgets/common/empty_state.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  TransactionType _selectedType = TransactionType.expense;

  bool _showArchived = false;

  Future<void> _openCategoryForm({Category? category}) async {
    final updated = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.categoryForm,
      arguments: category ?? _selectedType,
    );

    if (!mounted || updated != true) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Categories updated')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    return switch (provider.status) {
      CategoryStatus.initial || CategoryStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),

      CategoryStatus.error => EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load categories',
        description: provider.errorMessage ?? 'Please try again.',
        actionLabel: 'Retry',
        onAction: () => provider.retry(),
      ),

      CategoryStatus.loaded => _buildContent(provider),
    };
  }

  Widget _buildContent(CategoryProvider provider) {
    final categories = _showArchived
        ? provider.archivedCategories
              .where((category) => category.type == _selectedType)
              .toList()
        : provider.categoriesByType(_selectedType);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Expenses'),
                    icon: Icon(Icons.north_east),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.south_west),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedType = selection.first;
                  });
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${categories.length} categories',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Archived'),
                    selected: _showArchived,
                    onSelected: (value) {
                      setState(() {
                        _showArchived = value;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (!_showArchived)
                FilledButton.icon(
                  onPressed: provider.isSaving
                      ? null
                      : () => _openCategoryForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('New category'),
                ),
            ],
          ),
        ),

        Expanded(
          child: categories.isEmpty
              ? EmptyState(
                  icon: _showArchived
                      ? Icons.archive_outlined
                      : Icons.category_outlined,
                  title: _showArchived
                      ? 'No archived categories'
                      : 'No categories yet',
                  description: _showArchived
                      ? 'Archived categories will appear here.'
                      : 'Create a category to organize '
                            'your transactions.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      leading: CategoryIcon(category: category),
                      title: Text(category.name),
                      subtitle: category.isArchived
                          ? const Text('Archived')
                          : null,
                      trailing: category.isArchived
                          ? const Icon(Icons.archive_outlined)
                          : const Icon(Icons.chevron_right),
                      onTap: category.isArchived || provider.isSaving
                          ? null
                          : () => _openCategoryForm(category: category),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
