import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money_utils.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/entities/financial_transaction.dart';
import '../../../domain/enums/transaction_type.dart';

import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';

import '../../widgets/transaction/transaction_amount_field.dart';
import '../../widgets/transaction/transaction_category_picker.dart';

class TransactionFormScreen extends StatefulWidget {
  final FinancialTransaction? transaction;
  final TransactionType initialType;

  const TransactionFormScreen({
    super.key,
    this.transaction,
    this.initialType = TransactionType.expense,
  });

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late final String? _sessionUid;
  late final String? _currencyCode;

  late TransactionType _type;
  late DateTime _occurredAt;

  String? _categoryId;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    final transaction = widget.transaction;

    final profile = context.read<ProfileProvider>().profile;

    _sessionUid = profile?.uid;

    _currencyCode = transaction?.currencyCode ?? profile?.currencyCode;

    _titleController = TextEditingController(text: transaction?.title ?? '');

    _amountController = TextEditingController(
      text: transaction == null
          ? ''
          : MoneyUtils.toEditableAmount(transaction.amountMinor),
    );

    _noteController = TextEditingController(text: transaction?.note ?? '');

    _type = transaction?.type ?? widget.initialType;

    _categoryId = transaction?.categoryId;

    _occurredAt = transaction?.occurredAt.toLocal() ?? DateTime.now();
  }

  // Validate the current user session.

  bool get _sessionIsValid {
    final profile = context.read<ProfileProvider>().profile;

    return _sessionUid != null &&
        profile?.uid == _sessionUid &&
        profile?.currencyCode == _currencyCode;
  }

  // Retrieve selectable categories.

  List<Category> _availableCategories(CategoryProvider provider) {
    final categories = provider.categoriesByType(_type).toList();

    final originalCategoryId = widget.transaction?.categoryId;

    if (originalCategoryId != null) {
      final originalCategory = provider.getCategoryById(originalCategoryId);

      if (originalCategory != null &&
          originalCategory.isArchived &&
          originalCategory.type == _type &&
          _categoryId == originalCategoryId) {
        categories.add(originalCategory);
      }
    }

    return categories;
  }

  // Change transaction type.

  void _changeType(TransactionType type) {
    if (_type == type) return;

    setState(() {
      _type = type;

      // Reset incompatible category selection.
      _categoryId = null;
    });
  }

  // Select transaction date.

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final firstDate = DateTime(1900);

    final lastDate = DateTime(now.year + 100, 12, 31);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: _occurredAt.isBefore(firstDate) ? _occurredAt : firstDate,
      lastDate: _occurredAt.isAfter(lastDate) ? _occurredAt : lastDate,
    );

    if (!mounted || selectedDate == null) return;

    setState(() {
      _occurredAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _occurredAt.hour,
        _occurredAt.minute,
        _occurredAt.second,
      );
    });
  }

  // Save the financial transaction.

  Future<void> _saveTransaction() async {
    if (!_sessionIsValid) {
      _showMessage(
        'Your session or currency has changed. '
        'Please reopen this form.',
      );

      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final amountMinor = MoneyUtils.tryParseToMinorUnits(_amountController.text);

    if (amountMinor == null || _categoryId == null || _currencyCode == null) {
      return;
    }

    final categoryProvider = context.read<CategoryProvider>();

    final availableCategories = _availableCategories(categoryProvider);

    if (categoryProvider.status != CategoryStatus.loaded ||
        !availableCategories.any((category) => category.id == _categoryId)) {
      _showMessage('Select an available category.');

      return;
    }

    FocusScope.of(context).unfocus();

    final provider = context.read<TransactionProvider>();

    final transaction = FinancialTransaction(
      id: widget.transaction?.id ?? '',

      title: _titleController.text.trim(),

      amountMinor: amountMinor,

      type: _type,

      categoryId: _categoryId!,

      currencyCode: _currencyCode,

      occurredAt: _occurredAt,

      note: _noteController.text.trim(),

      createdAt: widget.transaction?.createdAt,

      updatedAt: widget.transaction?.updatedAt,
    );

    final success = _isEditing
        ? await provider.updateTransaction(transaction)
        : await provider.addTransaction(transaction);

    if (!mounted || !_sessionIsValid) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showMessage(provider.errorMessage ?? 'Unable to save transaction.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final transactionProvider = context.watch<TransactionProvider>();

    final categoryProvider = context.watch<CategoryProvider>();

    final profileProvider = context.watch<ProfileProvider>();

    final profile = profileProvider.profile;

    final sessionValid =
        _sessionUid != null &&
        profile?.uid == _sessionUid &&
        profile?.currencyCode == _currencyCode;

    if (!sessionValid) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Session changed. Please reopen this form.'),
        ),
      );
    }

    final isSaving = transactionProvider.isSaving;

    final canEdit =
        !isSaving &&
        transactionProvider.status == TransactionStatus.loaded &&
        categoryProvider.status == CategoryStatus.loaded;

    final categories = _availableCategories(categoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit transaction' : 'New transaction'),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              // Transaction type

              SizedBox(
                width: double.infinity,

                child: SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.north_east),
                    ),

                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Income'),
                      icon: Icon(Icons.south_west),
                    ),
                  ],

                  selected: {_type},

                  onSelectionChanged: canEdit
                      ? (selection) {
                          _changeType(selection.first);
                        }
                      : null,
                ),
              ),

              const SizedBox(height: 32),

              // Amount
              TransactionAmountField(
                controller: _amountController,
                currencyCode: _currencyCode!,
                enabled: canEdit,
              ),

              const SizedBox(height: 24),

              // Category
              TransactionCategoryPicker(
                categories: categories,
                selectedCategoryId: _categoryId,

                onChanged: canEdit
                    ? (value) {
                        setState(() {
                          _categoryId = value;
                        });
                      }
                    : null,
              ),

              if (categoryProvider.status == CategoryStatus.error) ...[
                const SizedBox(height: 8),

                Text(
                  categoryProvider.errorMessage ?? 'Unable to load categories.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),

                TextButton(
                  onPressed: () {
                    categoryProvider.retry();
                  },
                  child: const Text('Retry categories'),
                ),
              ] else if (categoryProvider.status == CategoryStatus.loaded &&
                  categories.isEmpty) ...[
                const SizedBox(height: 8),

                const Text(
                  'No available categories. Create one '
                  'from the Categories tab.',
                ),
              ],

              const SizedBox(height: 24),

              // Transaction title
              TextFormField(
                controller: _titleController,
                enabled: canEdit,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,

                decoration: const InputDecoration(
                  labelText: 'Transaction title',
                  hintText: 'e.g. Lunch with friends',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  final title = value?.trim() ?? '';

                  if (title.isEmpty) {
                    return 'Transaction title is required';
                  }

                  if (title.length > 100) {
                    return 'Transaction title is too long';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Transaction date
              OutlinedButton(
                onPressed: canEdit ? _pickDate : null,

                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),

                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(DateFormat.yMMMMd().format(_occurredAt)),
                      ),

                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Optional note
              TextFormField(
                controller: _noteController,
                enabled: canEdit,
                maxLines: 4,
                maxLength: 500,

                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Additional information',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if ((value?.trim().length ?? 0) > 500) {
                    return 'Note is too long';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Save button
              SizedBox(
                height: 54,

                child: FilledButton(
                  onPressed: canEdit ? _saveTransaction : null,

                  child: isSaving
                      ? const SizedBox.square(
                          dimension: 22,

                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Save transaction'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
