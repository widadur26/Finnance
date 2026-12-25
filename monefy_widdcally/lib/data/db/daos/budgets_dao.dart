import 'package:drift/drift.dart';

import '../../../domain/entities/budget.dart' as entities;
import '../database.dart';
import '../tables.dart';

part 'budgets_dao.g.dart';

/// Akses data anggaran bulanan.
@DriftAccessor(tables: [Budgets])
class BudgetsDao extends DatabaseAccessor<AppDatabase>
    with _$BudgetsDaoMixin {
  BudgetsDao(super.db);

  entities.Budget _map(Budget row) => entities.Budget(
        id: row.id,
        categoryId: row.categoryId,
        month: row.month,
        limitAmount: row.limitAmount,
        createdAt: row.createdAt,
      );

  SimpleSelectStatement<Budgets, Budget> _ordered() {
    final query = select(budgets)
      ..orderBy([
        (b) => OrderingTerm.desc(b.month),
        (b) => OrderingTerm.asc(b.id),
      ]);
    return query;
  }

  Stream<List<entities.Budget>> watchBudgets() => _ordered()
      .watch()
      .map((rows) => rows.map(_map).toList(growable: false));

  Future<List<entities.Budget>> getBudgets() async {
    final rows = await _ordered().get();
    return rows.map(_map).toList(growable: false);
  }

  Future<List<entities.Budget>> getBudgetsOfMonth(String month) async {
    final rows = await (_ordered()..where((b) => b.month.equals(month))).get();
    return rows.map(_map).toList(growable: false);
  }

  /// Simpan anggaran; jika kategori + bulan sudah ada maka diupdate.
  Future<int> saveBudget(entities.Budget budget) async {
    if (budget.id != null) {
      await (update(budgets)..where((b) => b.id.equals(budget.id!))).write(
        BudgetsCompanion(
          categoryId: Value(budget.categoryId),
          month: Value(budget.month),
          limitAmount: Value(budget.limitAmount),
        ),
      );
      return budget.id!;
    }

    final existing = await (select(budgets)
          ..where((b) =>
              b.categoryId.equals(budget.categoryId) &
              b.month.equals(budget.month)))
        .getSingleOrNull();
    if (existing != null) {
      await (update(budgets)..where((b) => b.id.equals(existing.id))).write(
        BudgetsCompanion(limitAmount: Value(budget.limitAmount)),
      );
      return existing.id;
    }

    return into(budgets).insert(BudgetsCompanion.insert(
      categoryId: budget.categoryId,
      month: budget.month,
      limitAmount: budget.limitAmount,
      createdAt: budget.createdAt,
    ));
  }

  Future<void> deleteBudget(int id) async {
    await (delete(budgets)..where((b) => b.id.equals(id))).go();
  }
}
