import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../domain/enums/transaction_type.dart';
import '../../../domain/enums/transaction_sort.dart';

import '../../../domain/usecases/transaction/filter_transactions.dart';
import '../../../domain/usecases/transaction/calculate_financial_summary.dart';

import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';

import '../../widgets/common/empty_state.dart';
import '../../widgets/transaction/transaction_tile.dart';
import '../../widgets/transaction/filtered_summary_card.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  final _filterTransactions = const FilterTransactions();
  final _calculateSummary = CalculateFinancialSummary();

  TransactionType? _selectedType;
  String? _selectedCategoryId;
  DateTimeRange? _selectedDateRange;

  TransactionSort _sort = TransactionSort.newest;

  // Reset filters.
  void _resetFilters() {
    setState(() {
      _searchController.clear();

      _selectedType = null;
      _selectedCategoryId = null;
      _selectedDateRange = null;

      _sort = TransactionSort.newest;
    });
  }

  // Select date range.
  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 100, 12, 31),
    );
    if (!mounted || range == null) return;
    setState(() {
      _selectedDateRange = range;
    });
  }

  // Format the selected date range.
  String get _dateRangeLabel {
    final range = _selectedDateRange;
    if (range == null) {
      return 'All dates';
    }
    final formatter = DateFormat.yMMMd();
    return '${formatter.format(range.start)}'
        ' - '
        '${formatter.format(range.end)}';
  }

  // Open transaction details.
  Future<void> _openTransactionDetails(String transactionId) async {
    final deleted = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.transactionDetails,
      arguments: transactionId,
    );

    if (!mounted || deleted != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
  }

  String _sortLabel(TransactionSort sort) {
    return switch (sort) {
      TransactionSort.newest => 'Newest first',
      TransactionSort.oldest => 'Oldest first',
      TransactionSort.highestAmount => 'Highest amount',
      TransactionSort.lowestAmount => 'Lowest amount',
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final currencyCode = context.select<ProfileProvider, String?>(
      (provider) => provider.profile?.currencyCode,
    );

    // Error state.
    if (provider.status == TransactionStatus.error) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load transactions',
        description: provider.errorMessage ?? 'Something went wrong.',
        actionLabel: 'Retry',
        onAction: () => provider.retry(),
      );
    }

    // Loading state.
    if (provider.status != TransactionStatus.loaded || currencyCode == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Retrieve original transactions.
    final allTransactions = provider.transactions;

    // Filter and sort.
    final transactions = _filterTransactions(
      allTransactions,
      query: _searchController.text,
      type: _selectedType,
      categoryId: _selectedCategoryId,
      startDate: _selectedDateRange?.start,
      endDate: _selectedDateRange?.end,
      sort: _sort,
    );

    // Calculate filtered summary.
    final summary = _calculateSummary(transactions);

    // Collect categories used by existing transactions.
    final categoryIds = <String>{
      ...allTransactions.map((transaction) => transaction.categoryId),
      ?_selectedCategoryId,
    }.toList();

    String categoryLabel(String id) {
      final category = categoryProvider.getCategoryById(id);
      if (category == null) {
        return 'Unknown category';
      }

      return category.isArchived
          ? '${category.name} (Archived)'
          : '${category.name} (${category.type.name})';
    }

    categoryIds.sort((a, b) => categoryLabel(a).compareTo(categoryLabel(b)));

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search field.
                TextField(
                  controller: _searchController,
                  onChanged: (_) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search transactions',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,

                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                // Transaction type filters.
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedType == null,
                      onSelected: (_) {
                        setState(() {
                          _selectedType = null;
                        });
                      },
                    ),

                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _selectedType == TransactionType.income,
                      onSelected: (_) {
                        setState(() {
                          _selectedType = TransactionType.income;
                          _selectedCategoryId = null;
                        });
                      },
                    ),

                    ChoiceChip(
                      label: const Text('Expenses'),
                      selected: _selectedType == TransactionType.expense,
                      onSelected: (_) {
                        setState(() {
                          _selectedType = TransactionType.expense;
                          _selectedCategoryId = null;
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Category filter.
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),

                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedCategoryId ?? '',
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('All categories'),
                        ),
                        ...categoryIds.map(
                          (id) => DropdownMenuItem(
                            value: id,

                            child: Text(
                              categoryLabel(id),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],

                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value == null || value.isEmpty
                              ? null
                              : value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Sorting.
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Sort by',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<TransactionSort>(
                      value: _sort,
                      isExpanded: true,
                      items: TransactionSort.values
                          .map(
                            (sort) => DropdownMenuItem(
                              value: sort,
                              child: Text(_sortLabel(sort)),
                            ),
                          )
                          .toList(),

                      onChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          _sort = value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Date filter.
                OutlinedButton.icon(
                  onPressed: _pickDateRange,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_dateRangeLabel, textAlign: TextAlign.center),
                ),

                if (_selectedDateRange != null)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedDateRange = null;
                      });
                    },

                    icon: const Icon(Icons.close),
                    label: const Text('Clear date range'),
                  ),

                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _resetFilters,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset filters'),
                  ),
                ),
                const SizedBox(height: 8),

                // Filtered financial totals.
                FilteredSummaryCard(
                  income: MoneyFormatter.format(
                    summary.incomeMinor,
                    currencyCode: currencyCode,
                  ),
                  expense: MoneyFormatter.format(
                    summary.expenseMinor,
                    currencyCode: currencyCode,
                  ),
                  transactionCount: summary.transactionCount,
                ),
              ],
            ),
          ),
        ),

        // Empty state.
        if (transactions.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: EmptyState(
                icon: Icons.search_off,
                title: allTransactions.isEmpty
                    ? 'No transactions yet'
                    : 'No matching transactions',

                description: allTransactions.isEmpty
                    ? 'Add your first income or expense.'
                    : 'Try changing your search or filters.',

                actionLabel: allTransactions.isEmpty ? null : 'Reset filters',
                onAction: allTransactions.isEmpty ? null : _resetFilters,
              ),
            ),
          )
        else
          // Transaction list.
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];

                return TransactionTile(
                  key: ValueKey(transaction.id),
                  transaction: transaction,
                  onTap: () {
                    _openTransactionDetails(transaction.id);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
