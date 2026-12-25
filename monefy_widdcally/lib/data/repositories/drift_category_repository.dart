import 'package:monefy_widdcally/data/db/database.dart' show AppDatabase;
import 'package:monefy_widdcally/domain/entities/category.dart';
import 'package:monefy_widdcally/domain/repositories/category_repository.dart';

/// Implementasi repository kategori berbasis Drift.
class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Category>> watchCategories() => _db.categoriesDao.watchCategories();

  @override
  Future<List<Category>> getCategories() => _db.categoriesDao.getCategories();

  @override
  Future<Category?> getCategory(int id) => _db.categoriesDao.getCategory(id);

  @override
  Future<int> insertCategory(Category category) =>
      _db.categoriesDao.insertCategory(category);

  @override
  Future<void> updateCategory(Category category) =>
      _db.categoriesDao.updateCategory(category);

  @override
  Future<void> deleteCategory(int id) => _db.categoriesDao.deleteCategory(id);
}
