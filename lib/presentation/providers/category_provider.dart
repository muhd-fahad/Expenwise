import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;

import '../../core/errors/category_failure.dart';

import '../../domain/entities/category.dart';
import '../../domain/enums/transaction_type.dart';

import '../../domain/usecases/category/ensure_default_categories.dart';
import '../../domain/usecases/category/watch_categories.dart';
import '../../domain/usecases/category/add_category.dart';
import '../../domain/usecases/category/update_category.dart';
import '../../domain/usecases/category/archive_category.dart';

enum CategoryStatus { initial, loading, loaded, error }

class CategoryProvider extends ChangeNotifier {
  final EnsureDefaultCategories _ensureDefaultCategories;
  final WatchCategories _watchCategories;
  final AddCategory _addCategory;
  final UpdateCategory _updateCategory;
  final ArchiveCategory _archiveCategory;

  CategoryProvider({
    required this._ensureDefaultCategories,
    required this._watchCategories,
    required this._addCategory,
    required this._updateCategory,
    required this._archiveCategory,
  });

  CategoryStatus _status = CategoryStatus.initial;

  List<Category> _categories = const [];

  String? _uid;
  String? _errorMessage;

  bool _isSaving = false;
  bool _isDisposed = false;

  int _sessionVersion = 0;

  StreamSubscription<List<Category>>? _subscription;

  // General getters

  CategoryStatus get status => _status;

  String? get errorMessage => _errorMessage;

  bool get isSaving => _isSaving;

  bool get isLoading => _status == CategoryStatus.loading;

  // Category getters

  List<Category> get allCategories => _categories;

  List<Category> get activeCategories =>
      List.unmodifiable(_categories.where((category) => !category.isArchived));

  List<Category> get archivedCategories =>
      List.unmodifiable(_categories.where((category) => category.isArchived));

  List<Category> get incomeCategories =>
      categoriesByType(TransactionType.income);

  List<Category> get expenseCategories =>
      categoriesByType(TransactionType.expense);

  // Filter active categories by type

  List<Category> categoriesByType(TransactionType type) {
    return List.unmodifiable(
      _categories.where(
        (category) => category.type == type && !category.isArchived,
      ),
    );
  }

  // Find a category by ID, including archived ones

  Category? getCategoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }

    return null;
  }

  // Synchronize user session

  void syncUser(String? uid) {
    if (_isDisposed || _uid == uid) return;

    _uid = uid;

    unawaited(_initializeCategories());
  }

  // Initialize category collection

  Future<void> _initializeCategories() async {
    if (_isDisposed) return;

    final version = ++_sessionVersion;
    final uid = _uid;

    final previousSubscription = _subscription;
    _subscription = null;

    _categories = const [];
    _errorMessage = null;
    _isSaving = false;

    _status = uid == null ? CategoryStatus.initial : CategoryStatus.loading;

    // Begin cancelling the old listener immediately.
    final cancellation = previousSubscription?.cancel();

    // Avoid notifying during ProxyProvider.update.
    await Future<void>.value();

    try {
      await cancellation;

      if (!_isCurrentSession(version)) return;

      _notify();

      if (uid == null) return;

      await _ensureDefaultCategories(uid);

      if (!_isCurrentSession(version)) return;

      _subscription = _watchCategories(uid).listen(
        (categories) {
          if (!_isCurrentSession(version)) return;

          _categories = List.unmodifiable(categories);

          _status = CategoryStatus.loaded;
          _errorMessage = null;

          _notify();
        },
        onError: (Object error) {
          if (!_isCurrentSession(version)) return;

          _handleError(error);
        },
      );
    } catch (error) {
      if (!_isCurrentSession(version)) return;

      _handleError(error);
    }
  }

  // Create category

  Future<bool> addCategory(Category category) {
    return _execute((uid) => _addCategory(uid: uid, category: category));
  }

  // Update category

  Future<bool> updateCategory(Category category) {
    return _execute((uid) => _updateCategory(uid: uid, category: category));
  }

  // Archive category

  Future<bool> archiveCategory(String categoryId) {
    return _execute(
      (uid) => _archiveCategory(uid: uid, categoryId: categoryId),
    );
  }

  // Handle write operations

  Future<bool> _execute(Future<void> Function(String uid) operation) async {
    final uid = _uid;

    if (uid == null ||
        _isDisposed ||
        _isSaving ||
        _status != CategoryStatus.loaded) {
      return false;
    }

    final version = _sessionVersion;

    _isSaving = true;
    _errorMessage = null;

    _notify();

    try {
      await operation(uid);

      return _isCurrentSession(version);
    } on CategoryFailure catch (error) {
      if (_isCurrentSession(version)) {
        _errorMessage = error.message;
      }

      return false;
    } catch (_) {
      if (_isCurrentSession(version)) {
        _errorMessage = 'Unable to complete category operation.';
      }

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isSaving = false;

        _notify();
      }
    }
  }

  // Retry initialization

  Future<void> retry() {
    return _initializeCategories();
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  // Handle initialization errors

  void _handleError(Object error) {
    _status = CategoryStatus.error;

    _errorMessage = error is CategoryFailure
        ? error.message
        : 'Unable to load categories.';

    _notify();
  }

  bool _isCurrentSession(int version) {
    return !_isDisposed && version == _sessionVersion;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _sessionVersion++;

    _subscription?.cancel();

    super.dispose();
  }
}
