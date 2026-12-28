import '../../entities/category.dart';
import '../../repositories/category_repository.dart';

class WatchCategories {
  final CategoryRepository _repository;

  const WatchCategories(this._repository);

  Stream<List<Category>> call(String uid) {
    return _repository.watchCategories(uid);
  }
}
