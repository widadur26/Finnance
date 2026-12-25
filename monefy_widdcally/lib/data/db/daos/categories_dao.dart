import 'package:drift/drift.dart';

import '../../../core/errors.dart';
import '../../../domain/entities/category.dart' as entities;
import '../database.dart';
import '../tables.dart';

part 'categories_dao.g.dart';

/// Akses data kategori.
@DriftAccessor(tables: [Categories, Transactions, Budgets])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  entities.Category _map(Category row) => entities.Category(
        id: row.id,
        name: row.name,
        type: entities.CategoryTypeX.fromName(row.type),
        colorValue: row.colorValue,
        iconKey: row.iconKey,
        isSystem: row.isSystem,
        createdAt: row.createdAt,
      );

  Stream<List<entities.Category>> watchCategories() {
    final query = select(categories)
      ..orderBy([
        (c) => OrderingTerm.asc(c.type),
        (c) => OrderingTerm.asc(c.id),
      ]);
    return query.watch().map((rows) => rows.map(_map).toList(growable: false));
  }

  Future<List<entities.Category>> getCategories() async {
    final query = select(categories)
      ..orderBy([
        (c) => OrderingTerm.asc(c.type),
        (c) => OrderingTerm.asc(c.id),
      ]);
    final rows = await query.get();
    return rows.map(_map).toList(growable: false);
  }

  Future<entities.Category?> getCategory(int id) async {
    final row = await (select(categories)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<int> insertCategory(entities.Category category) {
    return into(categories).insert(CategoriesCompanion.insert(
      name: category.name,
      type: category.type.name,
      colorValue: category.colorValue,
      iconKey: category.iconKey,
      isSystem: Value(category.isSystem),
      createdAt: category.createdAt,
    ));
  }

  Future<void> updateCategory(entities.Category category) async {
    await (update(categories)..where((c) => c.id.equals(category.id!))).write(
      CategoriesCompanion(
        name: Value(category.name),
        type: Value(category.type.name),
        colorValue: Value(category.colorValue),
        iconKey: Value(category.iconKey),
      ),
    );
  }

  Future<void> deleteCategory(int id) async {
    await transaction(() async {
      final category = await (select(categories)..where((c) => c.id.equals(id)))
          .getSingleOrNull();
      if (category == null) return;

      final usage = await _usageCount(id);
      if (usage > 0) {
        final fallback = await _fallbackCategory(category.type, id);
        if (fallback == null) throw const LastCategoryException();

        // Pindahkan transaksi lama agar riwayat tidak rusak.
        await (update(transactions)..where((t) => t.categoryId.equals(id)))
            .write(TransactionsCompanion(categoryId: Value(fallback)));
      }

      await (delete(budgets)..where((b) => b.categoryId.equals(id))).go();
      await (delete(categories)..where((c) => c.id.equals(id))).go();
    });
  }

  /// Kategori pengganti: "Lainnya" bawaan sejenis, atau kategori apa pun.
  Future<int?> _fallbackCategory(String type, int excludeId) async {
    final query = select(categories)
      ..where((c) => c.type.equals(type) & c.id.isNotValue(excludeId));
    final rows = await query.get();
    if (rows.isEmpty) return null;
    for (final row in rows) {
      if (row.isSystem && row.name == 'Lainnya') return row.id;
    }
    return rows.first.id;
  }

  Future<int> _usageCount(int categoryId) async {
    final count = countAll();
    final query = selectOnly(transactions)
      ..addColumns([count])
      ..where(transactions.categoryId.equals(categoryId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
