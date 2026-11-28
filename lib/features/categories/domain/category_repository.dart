import 'category.dart';

abstract class CategoryRepository {
  Stream<List<Category>> watchAll({String? spaceId});
  Future<List<Category>> getAll();
  Future<Category?> findById(String id);
  Future<void> upsert(Category category);
  Future<void> delete(String id);
}
