import '../entities/category.dart';

abstract interface class CategoryRepository {
  Future<void> ensureDefaultCategories(String uid);

  Stream<List<Category>> watchCategories(String uid);

  Future<void> addCategory({required String uid, required Category category});

  Future<void> updateCategory({
    required String uid,
    required Category category,
  });

  Future<void> archiveCategory({
    required String uid,
    required String categoryId,
  });
}
