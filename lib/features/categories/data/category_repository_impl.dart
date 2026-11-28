import '../../../core/database/app_database.dart';
import '../domain/category.dart';
import '../domain/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Category>> watchAll({String? spaceId}) {
    final query = _db.select(_db.categories);
    if (spaceId != null) {
      query.where((c) => c.spaceId.equals(spaceId));
    }
    return query.map(_mapRow).watch();
  }

  @override
  Future<List<Category>> getAll() => _db
      .select(_db.categories)
      .get()
      .then((rows) => rows.map(_mapRow).toList());

  @override
  Future<Category?> findById(String id) async {
    final row = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> upsert(Category category) async {
    await _db
        .into(_db.categories)
        .insertOnConflictUpdate(
          CategoriesCompanion.insert(
            id: category.id,
            spaceId: category.spaceId,
            name: category.name,
            kind: category.kind,
            createdAt: category.createdAt,
            updatedAt: category.updatedAt,
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
  }
}

Category _mapRow(CategoryRow row) => Category(
  id: row.id,
  spaceId: row.spaceId,
  name: row.name,
  kind: row.kind,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);
