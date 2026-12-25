import 'package:monefy_widdcally/data/db/database.dart' show AppDatabase;
import 'package:monefy_widdcally/domain/entities/budget.dart';
import 'package:monefy_widdcally/domain/repositories/budget_repository.dart';

/// Implementasi repository anggaran berbasis Drift.
class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Budget>> watchBudgets() => _db.budgetsDao.watchBudgets();

  @override
  Future<List<Budget>> getBudgets() => _db.budgetsDao.getBudgets();

  @override
  Future<List<Budget>> getBudgetsOfMonth(String month) =>
      _db.budgetsDao.getBudgetsOfMonth(month);

  @override
  Future<int> saveBudget(Budget budget) => _db.budgetsDao.saveBudget(budget);

  @override
  Future<void> deleteBudget(int id) => _db.budgetsDao.deleteBudget(id);
}
