import '../entities/category.dart';

/// Kontrak akses data kategori.
abstract class CategoryRepository {
  Stream<List<Category>> watchCategories();

  Future<List<Category>> getCategories();

  Future<Category?> getCategory(int id);

  Future<int> insertCategory(Category category);

  Future<void> updateCategory(Category category);

  /// Menghapus kategori.
  ///
  /// Transaksi terkait dipindahkan ke kategori "Lainnya" sejenis
  /// agar riwayat tidak rusak, lalu anggaran kategori ikut dihapus.
  Future<void> deleteCategory(int id);
}
