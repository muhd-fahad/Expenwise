import '../../repositories/category_repository.dart';

class EnsureDefaultCategories {
  final CategoryRepository _repository;

  const EnsureDefaultCategories(this._repository);

  Future<void> call(String uid) {
    return _repository.ensureDefaultCategories(uid);
  }
}
