import '../../../core/errors/category_failure.dart';

import '../../entities/category.dart';
import '../../repositories/category_repository.dart';

class UpdateCategory {
  final CategoryRepository _repository;

  const UpdateCategory(this._repository);

  Future<void> call({required String uid, required Category category}) {
    final name = category.name.trim();

    if (uid.isEmpty || category.id.isEmpty) {
      throw const CategoryFailure('Invalid category.');
    }

    if (name.isEmpty || name.length > 40) {
      throw const CategoryFailure('Enter a valid category name.');
    }

    return _repository.updateCategory(
      uid: uid,
      category: category.copyWith(name: name),
    );
  }
}
