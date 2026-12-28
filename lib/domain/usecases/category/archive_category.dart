import '../../../core/errors/category_failure.dart';

import '../../repositories/category_repository.dart';

class ArchiveCategory {
  final CategoryRepository _repository;

  const ArchiveCategory(this._repository);

  Future<void> call({required String uid, required String categoryId}) {
    if (uid.isEmpty || categoryId.isEmpty) {
      throw const CategoryFailure('Invalid category.');
    }

    return _repository.archiveCategory(uid: uid, categoryId: categoryId);
  }
}
