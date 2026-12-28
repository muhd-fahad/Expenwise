import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/category_colors.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/enums/transaction_type.dart';

import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';

import '../../widgets/category/category_icon.dart';
import '../../widgets/category/category_icon_picker.dart';
import '../../widgets/category/category_color_picker.dart';

class CategoryFormScreen extends StatefulWidget {
  final Category? category;
  final TransactionType initialType;

  const CategoryFormScreen({
    super.key,
    this.category,
    this.initialType = TransactionType.expense,
  });

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final String? _sessionUid;

  late TransactionType _type;
  late String _iconKey;
  late int _colorValue;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _sessionUid = context.read<ProfileProvider>().profile?.uid;

    _nameController = TextEditingController(text: category?.name ?? '');

    _type = category?.type ?? widget.initialType;

    _iconKey = category?.iconKey ?? 'other';

    _colorValue = category?.colorValue ?? CategoryColors.defaultColor;

    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    setState(() {});
  }

  bool get _sessionIsValid {
    final currentUid = context.read<ProfileProvider>().profile?.uid;

    return _sessionUid != null && _sessionUid == currentUid;
  }

  Category get _draftCategory {
    return Category(
      id: widget.category?.id ?? '',
      name: _nameController.text.trim(),
      type: _type,
      iconKey: _iconKey,
      colorValue: _colorValue,
      isArchived: widget.category?.isArchived ?? false,
      createdAt: widget.category?.createdAt,
    );
  }

  // Save category

  Future<void> _saveCategory() async {
    if (!_sessionIsValid) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final provider = context.read<CategoryProvider>();

    final category = _draftCategory;

    final success = _isEditing
        ? await provider.updateCategory(category)
        : await provider.addCategory(category);

    if (!mounted || !_sessionIsValid) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showMessage(provider.errorMessage ?? 'Unable to save category.');
    }
  }

  // Archive category

  Future<void> _archiveCategory() async {
    final category = widget.category;

    if (category == null || !_sessionIsValid) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Archive category?'),
          content: Text(
            '"${category.name}" will no longer appear '
            'when creating new transactions. Existing '
            'transactions will not be affected.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || !_sessionIsValid) {
      return;
    }

    final provider = context.read<CategoryProvider>();

    final success = await provider.archiveCategory(category.id);

    if (!mounted || !_sessionIsValid) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showMessage(provider.errorMessage ?? 'Unable to archive category.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final provider = context.watch<CategoryProvider>();

    final currentUid = context.select(
      (ProfileProvider provider) => provider.profile?.uid,
    );

    final isSaving = provider.isSaving;

    final canEdit = provider.status == CategoryStatus.loaded && !isSaving;

    if (currentUid == null || currentUid != _sessionUid) {
      return const Scaffold(
        body: Center(child: Text('Session is no longer available.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit category' : 'New category'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Live preview

              Center(child: CategoryIcon(category: _draftCategory, size: 80)),

              const SizedBox(height: 12),

              Text(
                _nameController.text.trim().isEmpty
                    ? 'Category name'
                    : _nameController.text.trim(),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),

              const SizedBox(height: 32),

              // Category name
              TextFormField(
                controller: _nameController,
                enabled: canEdit,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Category name',
                  hintText: 'Enter category name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.isEmpty) {
                    return 'Category name is required';
                  }

                  if (name.length > 40) {
                    return 'Category name is too long';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Transaction type
              Text('Transaction type', style: theme.textTheme.titleMedium),

              const SizedBox(height: 12),

              SegmentedButton<TransactionType>(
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
                onSelectionChanged: !canEdit || _isEditing
                    ? null
                    : (selection) {
                        setState(() {
                          _type = selection.first;
                        });
                      },
              ),

              if (_isEditing) ...[
                const SizedBox(height: 8),
                Text(
                  'Transaction type cannot be changed.',
                  style: theme.textTheme.bodySmall,
                ),
              ],

              const SizedBox(height: 24),

              // Icon picker
              Text('Choose icon', style: theme.textTheme.titleMedium),

              const SizedBox(height: 12),

              CategoryIconPicker(
                selectedIcon: _iconKey,
                colorValue: _colorValue,
                onChanged: !canEdit
                    ? null
                    : (value) {
                        setState(() {
                          _iconKey = value;
                        });
                      },
              ),

              const SizedBox(height: 24),

              // Color picker
              Text('Choose color', style: theme.textTheme.titleMedium),

              const SizedBox(height: 12),

              CategoryColorPicker(
                selectedColor: _colorValue,
                onChanged: !canEdit
                    ? null
                    : (value) {
                        setState(() {
                          _colorValue = value;
                        });
                      },
              ),

              const SizedBox(height: 32),

              // Save button
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: canEdit ? _saveCategory : null,
                  child: isSaving
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Create category'),
                ),
              ),

              // Archive action
              if (_isEditing && !widget.category!.isArchived) ...[
                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: canEdit ? _archiveCategory : null,
                  icon: const Icon(Icons.archive_outlined),
                  label: const Text('Archive category'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
