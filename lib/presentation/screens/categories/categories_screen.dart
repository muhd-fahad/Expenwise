import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
    final categories = provider.categoriesByType(_selectedType);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<TransactionType>(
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
          ),
        ),

        Expanded(
          child: categories.isEmpty
              ? const EmptyState(
                  icon: Icons.category_outlined,
                  title: 'No categories',
                  description:
                      'Your active categories '
                      'will appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    return _CategoryTile(category: categories[index]);
                  },
                ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      leading: CategoryIcon(category: category),
      title: Text(category.name),
    );
  }
}
