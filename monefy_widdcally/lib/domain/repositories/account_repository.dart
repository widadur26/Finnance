import '../entities/account.dart';

/// Kontrak akses data akun keuangan.
abstract class AccountRepository {
  /// Stream daftar akun aktif beserta saldo terkini.
  Stream<List<Account>> watchAccounts();

  Future<List<Account>> getAccounts();

  Future<Account?> getAccount(int id);

  Future<int> insertAccount(Account account);

  Future<void> updateAccount(Account account);

  /// Menghapus akun. Gagal jika masih ada transaksi terkait.
  Future<void> deleteAccount(int id);

  /// Arsipkan akun agar tidak muncul di pemilihan transaksi.
  Future<void> setArchived(int id, bool archived);

  /// Saldo terkini satu akun (saldo awal +/- mutasi).
  Future<int> balanceOf(int accountId);
}
