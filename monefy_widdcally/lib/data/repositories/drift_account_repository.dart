import 'package:monefy_widdcally/data/db/database.dart' show AppDatabase;
import 'package:monefy_widdcally/domain/entities/account.dart';
import 'package:monefy_widdcally/domain/repositories/account_repository.dart';

/// Implementasi repository akun berbasis Drift.
class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Account>> watchAccounts() => _db.accountsDao.watchAccounts();

  @override
  Future<List<Account>> getAccounts() => _db.accountsDao.getAccounts();

  @override
  Future<Account?> getAccount(int id) => _db.accountsDao.getAccount(id);

  @override
  Future<int> insertAccount(Account account) =>
      _db.accountsDao.insertAccount(account);

  @override
  Future<void> updateAccount(Account account) =>
      _db.accountsDao.updateAccount(account);

  @override
  Future<void> deleteAccount(int id) => _db.accountsDao.deleteAccount(id);

  @override
  Future<void> setArchived(int id, bool archived) =>
      _db.accountsDao.setArchived(id, archived);

  @override
  Future<int> balanceOf(int accountId) => _db.accountsDao.balanceOf(accountId);
}
