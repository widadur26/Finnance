/// Jenis kategori: pemasukan atau pengeluaran.
enum CategoryType {
  income,
  expense,
}

extension CategoryTypeX on CategoryType {
  String get label => switch (this) {
        CategoryType.income => 'Pemasukan',
        CategoryType.expense => 'Pengeluaran',
      };

  static CategoryType fromName(String name) => CategoryType.values.firstWhere(
        (e) => e.name == name,
        orElse: () => CategoryType.expense,
      );
}

/// Kategori transaksi (dapat dibuat sendiri oleh pengguna).
class Category {
  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    required this.iconKey,
    this.isSystem = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final CategoryType type;
  final int colorValue;
  final String iconKey;

  /// Kategori bawaan aplikasi; tetap bisa diubah namanya, tetapi
  /// penghapusan dibatasi agar data lama tidak rusak.
  final bool isSystem;
  final DateTime createdAt;

  Category copyWith({
    int? id,
    String? name,
    CategoryType? type,
    int? colorValue,
    String? iconKey,
    bool? isSystem,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
