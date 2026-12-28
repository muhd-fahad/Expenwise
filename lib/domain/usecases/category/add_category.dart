import '../../../core/errors/category_failure.dart';

import '../../entities/category.dart';
import '../../repositories/category_repository.dart';

class AddCategory {
  final CategoryRepository _repository;

  const AddCategory(this._repository);

  Future<void> call({required String uid, required Category category}) {
    final name = category.name.trim();

    if (uid.isEmpty) {
      throw const CategoryFailure('Invalid user.');
    }

    if (name.isEmpty) {
      throw const CategoryFailure('Category name is required.');
    }

    if (name.length > 40) {
      throw const CategoryFailure('Category name is too long.');
    }

    return _repository.addCategory(
      uid: uid,
      category: category.copyWith(name: name),
    );
  }
}
