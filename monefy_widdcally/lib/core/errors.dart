/// Error domain yang dipahami lapisan presentasi.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Akun masih memiliki transaksi dan tidak boleh dihapus.
class AccountInUseException extends AppException {
  const AccountInUseException()
      : super('Akun masih memiliki transaksi dan tidak dapat dihapus.');
}

/// Kategori terakhir pada sebuah jenis tidak boleh dihapus.
class LastCategoryException extends AppException {
  const LastCategoryException()
      : super('Tidak dapat menghapus kategori terakhir pada jenis ini.');
}

/// Data restore tidak valid.
class InvalidBackupException extends AppException {
  const InvalidBackupException()
      : super('File backup tidak valid atau rusak.');
}
