import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/default_categories.dart';
import '../../core/errors/category_failure.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

import '../datasources/firestore_category_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final FirestoreCategoryDataSource _dataSource;

  const CategoryRepositoryImpl(this._dataSource);

  @override
  Future<void> ensureDefaultCategories(String uid) {
    return _execute(() async {
      final categories = DefaultCategories.values
          .map(CategoryModel.fromEntity)
          .toList();

      await _dataSource.ensureDefaultCategories(
        uid: uid,
        categories: categories,
      );
    });
  }

  @override
  Stream<List<Category>> watchCategories(String uid) async* {
    try {
      await for (final models in _dataSource.watchCategories(uid)) {
        yield models.map((model) => model.toEntity()).toList();
      }
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const CategoryFailure('Invalid category data.');
    } on TypeError {
      throw const CategoryFailure('Invalid category data format.');
    } on ArgumentError {
      throw const CategoryFailure('Invalid category value.');
    }
  }

  @override
  Future<void> addCategory({required String uid, required Category category}) {
    return _execute(
      () => _dataSource.addCategory(
        uid: uid,
        category: CategoryModel.fromEntity(category),
      ),
    );
  }

  @override
  Future<void> updateCategory({
    required String uid,
    required Category category,
  }) {
    return _execute(
      () => _dataSource.updateCategory(
        uid: uid,
        category: CategoryModel.fromEntity(category),
      ),
    );
  }

  @override
  Future<void> archiveCategory({
    required String uid,
    required String categoryId,
  }) {
    return _execute(
      () => _dataSource.archiveCategory(uid: uid, categoryId: categoryId),
    );
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const CategoryFailure('Invalid category data.');
    } on TypeError {
      throw const CategoryFailure('Invalid category data format.');
    } on ArgumentError {
      throw const CategoryFailure('Invalid category value.');
    }
  }

  CategoryFailure _mapException(FirebaseException error) {
    final message = switch (error.code) {
      'permission-denied' => 'You cannot access these categories.',

      'unavailable' => 'Service unavailable. Check your connection.',

      'not-found' => 'Category was not found.',

      'unauthenticated' => 'Please sign in again.',

      'deadline-exceeded' => 'The request timed out. Please try again.',

      'resource-exhausted' => 'Service limit reached. Try again later.',

      'aborted' => 'The operation was interrupted. Try again.',

      _ => 'Unable to complete the category operation.',
    };

    return CategoryFailure(message, code: error.code);
  }
}
