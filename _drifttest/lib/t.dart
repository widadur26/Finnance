import 'package:drift/drift.dart';

part 't.g.dart';

class Cats extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class Owners extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get catId => integer().nullable().references(Cats, #id)();
}

@DriftAccessor(tables: [Cats, Owners])
class OwnersDao extends DatabaseAccessor<TDb> with _$OwnersDaoMixin {
  OwnersDao(super.db);
}

@DriftDatabase(tables: [Cats, Owners], daos: [OwnersDao])
class TDb extends _$TDb {
  TDb(super.e);
  @override
  int get schemaVersion => 1;
}
