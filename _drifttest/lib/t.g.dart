// GENERATED CODE - DO NOT MODIFY BY HAND

part of 't.dart';

// ignore_for_file: type=lint
mixin _$OwnersDaoMixin on DatabaseAccessor<TDb> {
  $CatsTable get cats => attachedDatabase.cats;
  $OwnersTable get owners => attachedDatabase.owners;
  OwnersDaoManager get managers => OwnersDaoManager(this);
}

class OwnersDaoManager {
  final _$OwnersDaoMixin _db;
  OwnersDaoManager(this._db);
  $$CatsTableTableManager get cats =>
      $$CatsTableTableManager(_db.attachedDatabase, _db.cats);
  $$OwnersTableTableManager get owners =>
      $$OwnersTableTableManager(_db.attachedDatabase, _db.owners);
}

class $CatsTable extends Cats with TableInfo<$CatsTable, Cat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cats';
  @override
  VerificationContext validateIntegrity(Insertable<Cat> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cat(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  $CatsTable createAlias(String alias) {
    return $CatsTable(attachedDatabase, alias);
  }
}

class Cat extends DataClass implements Insertable<Cat> {
  final int id;
  final String name;
  const Cat({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CatsCompanion toCompanion(bool nullToAbsent) {
    return CatsCompanion(
      id: Value(id),
      name: Value(name),
    );
  }

  factory Cat.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cat(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Cat copyWith({int? id, String? name}) => Cat(
        id: id ?? this.id,
        name: name ?? this.name,
      );
  Cat copyWithCompanion(CatsCompanion data) {
    return Cat(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cat(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cat && other.id == this.id && other.name == this.name);
}

class CatsCompanion extends UpdateCompanion<Cat> {
  final Value<int> id;
  final Value<String> name;
  const CatsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  CatsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<Cat> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  CatsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return CatsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $OwnersTable extends Owners with TableInfo<$OwnersTable, Owner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _catIdMeta = const VerificationMeta('catId');
  @override
  late final GeneratedColumn<int> catId = GeneratedColumn<int>(
      'cat_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES cats (id)'));
  @override
  List<GeneratedColumn> get $columns => [id, catId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owners';
  @override
  VerificationContext validateIntegrity(Insertable<Owner> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cat_id')) {
      context.handle(
          _catIdMeta, catId.isAcceptableOrUnknown(data['cat_id']!, _catIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Owner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Owner(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      catId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cat_id']),
    );
  }

  @override
  $OwnersTable createAlias(String alias) {
    return $OwnersTable(attachedDatabase, alias);
  }
}

class Owner extends DataClass implements Insertable<Owner> {
  final int id;
  final int? catId;
  const Owner({required this.id, this.catId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || catId != null) {
      map['cat_id'] = Variable<int>(catId);
    }
    return map;
  }

  OwnersCompanion toCompanion(bool nullToAbsent) {
    return OwnersCompanion(
      id: Value(id),
      catId:
          catId == null && nullToAbsent ? const Value.absent() : Value(catId),
    );
  }

  factory Owner.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Owner(
      id: serializer.fromJson<int>(json['id']),
      catId: serializer.fromJson<int?>(json['catId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'catId': serializer.toJson<int?>(catId),
    };
  }

  Owner copyWith({int? id, Value<int?> catId = const Value.absent()}) => Owner(
        id: id ?? this.id,
        catId: catId.present ? catId.value : this.catId,
      );
  Owner copyWithCompanion(OwnersCompanion data) {
    return Owner(
      id: data.id.present ? data.id.value : this.id,
      catId: data.catId.present ? data.catId.value : this.catId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Owner(')
          ..write('id: $id, ')
          ..write('catId: $catId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, catId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Owner && other.id == this.id && other.catId == this.catId);
}

class OwnersCompanion extends UpdateCompanion<Owner> {
  final Value<int> id;
  final Value<int?> catId;
  const OwnersCompanion({
    this.id = const Value.absent(),
    this.catId = const Value.absent(),
  });
  OwnersCompanion.insert({
    this.id = const Value.absent(),
    this.catId = const Value.absent(),
  });
  static Insertable<Owner> custom({
    Expression<int>? id,
    Expression<int>? catId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catId != null) 'cat_id': catId,
    });
  }

  OwnersCompanion copyWith({Value<int>? id, Value<int?>? catId}) {
    return OwnersCompanion(
      id: id ?? this.id,
      catId: catId ?? this.catId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (catId.present) {
      map['cat_id'] = Variable<int>(catId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnersCompanion(')
          ..write('id: $id, ')
          ..write('catId: $catId')
          ..write(')'))
        .toString();
  }
}

abstract class _$TDb extends GeneratedDatabase {
  _$TDb(QueryExecutor e) : super(e);
  $TDbManager get managers => $TDbManager(this);
  late final $CatsTable cats = $CatsTable(this);
  late final $OwnersTable owners = $OwnersTable(this);
  late final OwnersDao ownersDao = OwnersDao(this as TDb);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cats, owners];
}

typedef $$CatsTableCreateCompanionBuilder = CatsCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$CatsTableUpdateCompanionBuilder = CatsCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$CatsTableReferences
    extends BaseReferences<_$TDb, $CatsTable, Cat> {
  $$CatsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OwnersTable, List<Owner>> _ownersRefsTable(
          _$TDb db) =>
      MultiTypedResultKey.fromTable(db.owners,
          aliasName: 'cats__id__owners__cat_id');

  $$OwnersTableProcessedTableManager get ownersRefs {
    final manager = $$OwnersTableTableManager($_db, $_db.owners)
        .filter((f) => f.catId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ownersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CatsTableFilterComposer extends Composer<_$TDb, $CatsTable> {
  $$CatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  Expression<bool> ownersRefs(
      Expression<bool> Function($$OwnersTableFilterComposer f) f) {
    final $$OwnersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.owners,
        getReferencedColumn: (t) => t.catId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OwnersTableFilterComposer(
              $db: $db,
              $table: $db.owners,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CatsTableOrderingComposer extends Composer<_$TDb, $CatsTable> {
  $$CatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));
}

class $$CatsTableAnnotationComposer extends Composer<_$TDb, $CatsTable> {
  $$CatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> ownersRefs<T extends Object>(
      Expression<T> Function($$OwnersTableAnnotationComposer a) f) {
    final $$OwnersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.owners,
        getReferencedColumn: (t) => t.catId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$OwnersTableAnnotationComposer(
              $db: $db,
              $table: $db.owners,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CatsTableTableManager extends RootTableManager<
    _$TDb,
    $CatsTable,
    Cat,
    $$CatsTableFilterComposer,
    $$CatsTableOrderingComposer,
    $$CatsTableAnnotationComposer,
    $$CatsTableCreateCompanionBuilder,
    $$CatsTableUpdateCompanionBuilder,
    (Cat, $$CatsTableReferences),
    Cat,
    PrefetchHooks Function({bool ownersRefs})> {
  $$CatsTableTableManager(_$TDb db, $CatsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) =>
              CatsCompanion(
            id: id,
            name: name,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) =>
              CatsCompanion.insert(
            id: id,
            name: name,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CatsTable, Cat>(table),
                    $$CatsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({ownersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ownersRefs) db.owners],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ownersRefs)
                    await $_getPrefetchedDataByColumns<Cat, $CatsTable, Owner,
                            $OwnersTable>(
                        currentTable: table,
                        referencedTable:
                            $$CatsTableReferences._ownersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CatsTableReferences(db, table, p0).ownersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'cat_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CatsTableProcessedTableManager = ProcessedTableManager<
    _$TDb,
    $CatsTable,
    Cat,
    $$CatsTableFilterComposer,
    $$CatsTableOrderingComposer,
    $$CatsTableAnnotationComposer,
    $$CatsTableCreateCompanionBuilder,
    $$CatsTableUpdateCompanionBuilder,
    (Cat, $$CatsTableReferences),
    Cat,
    PrefetchHooks Function({bool ownersRefs})>;
typedef $$OwnersTableCreateCompanionBuilder = OwnersCompanion Function({
  Value<int> id,
  Value<int?> catId,
});
typedef $$OwnersTableUpdateCompanionBuilder = OwnersCompanion Function({
  Value<int> id,
  Value<int?> catId,
});

final class $$OwnersTableReferences
    extends BaseReferences<_$TDb, $OwnersTable, Owner> {
  $$OwnersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CatsTable _catIdTable(_$TDb db) =>
      db.cats.createAlias('owners__cat_id__cats__id');

  $$CatsTableProcessedTableManager? get catId {
    final $_column = $_itemColumn<int>('cat_id');
    if ($_column == null) return null;
    final manager = $$CatsTableTableManager($_db, $_db.cats)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_catIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$OwnersTableFilterComposer extends Composer<_$TDb, $OwnersTable> {
  $$OwnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  $$CatsTableFilterComposer get catId {
    final $$CatsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.catId,
        referencedTable: $db.cats,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CatsTableFilterComposer(
              $db: $db,
              $table: $db.cats,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OwnersTableOrderingComposer extends Composer<_$TDb, $OwnersTable> {
  $$OwnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  $$CatsTableOrderingComposer get catId {
    final $$CatsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.catId,
        referencedTable: $db.cats,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CatsTableOrderingComposer(
              $db: $db,
              $table: $db.cats,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OwnersTableAnnotationComposer extends Composer<_$TDb, $OwnersTable> {
  $$OwnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$CatsTableAnnotationComposer get catId {
    final $$CatsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.catId,
        referencedTable: $db.cats,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CatsTableAnnotationComposer(
              $db: $db,
              $table: $db.cats,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$OwnersTableTableManager extends RootTableManager<
    _$TDb,
    $OwnersTable,
    Owner,
    $$OwnersTableFilterComposer,
    $$OwnersTableOrderingComposer,
    $$OwnersTableAnnotationComposer,
    $$OwnersTableCreateCompanionBuilder,
    $$OwnersTableUpdateCompanionBuilder,
    (Owner, $$OwnersTableReferences),
    Owner,
    PrefetchHooks Function({bool catId})> {
  $$OwnersTableTableManager(_$TDb db, $OwnersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> catId = const Value.absent(),
          }) =>
              OwnersCompanion(
            id: id,
            catId: catId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> catId = const Value.absent(),
          }) =>
              OwnersCompanion.insert(
            id: id,
            catId: catId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$OwnersTable, Owner>(table),
                    $$OwnersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({catId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (catId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.catId,
                    referencedTable: $$OwnersTableReferences._catIdTable(db),
                    referencedColumn:
                        $$OwnersTableReferences._catIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$OwnersTableProcessedTableManager = ProcessedTableManager<
    _$TDb,
    $OwnersTable,
    Owner,
    $$OwnersTableFilterComposer,
    $$OwnersTableOrderingComposer,
    $$OwnersTableAnnotationComposer,
    $$OwnersTableCreateCompanionBuilder,
    $$OwnersTableUpdateCompanionBuilder,
    (Owner, $$OwnersTableReferences),
    Owner,
    PrefetchHooks Function({bool catId})>;

class $TDbManager {
  final _$TDb _db;
  $TDbManager(this._db);
  $$CatsTableTableManager get cats => $$CatsTableTableManager(_db, _db.cats);
  $$OwnersTableTableManager get owners =>
      $$OwnersTableTableManager(_db, _db.owners);
}
