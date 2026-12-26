/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import 'borrow_status.dart' as _i02oesee;

/// Persistent record of an item lent between users with cost-based return tracking.
///
/// Items costing strictly more than 5 rupees (`costRupees > 5`) require return.
abstract class BorrowItem
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  BorrowItem._({
    this.id,
    required this.ownerUserId,
    required this.ownerName,
    required this.borrowerName,
    this.borrowerUserId,
    this.borrowerEmail,
    required this.itemName,
    required this.costRupees,
    required this.requiresReturn,
    _i02oesee.BorrowStatus? status,
    this.notes,
    this.roomId,
    DateTime? borrowedAt,
    this.returnedAt,
    DateTime? updatedAt,
  }) : status = status ?? _i02oesee.BorrowStatus.borrowed,
       borrowedAt = borrowedAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory BorrowItem({
    int? id,
    required _is.UuidValue ownerUserId,
    required String ownerName,
    required String borrowerName,
    _is.UuidValue? borrowerUserId,
    String? borrowerEmail,
    required String itemName,
    required double costRupees,
    required bool requiresReturn,
    _i02oesee.BorrowStatus? status,
    String? notes,
    int? roomId,
    DateTime? borrowedAt,
    DateTime? returnedAt,
    DateTime? updatedAt,
  }) = _BorrowItemImpl;

  factory BorrowItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return BorrowItem(
      id: jsonSerialization['id'] as int?,
      ownerUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['ownerUserId'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      borrowerName: jsonSerialization['borrowerName'] as String,
      borrowerUserId: jsonSerialization['borrowerUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['borrowerUserId'],
            ),
      borrowerEmail: jsonSerialization['borrowerEmail'] as String?,
      itemName: jsonSerialization['itemName'] as String,
      costRupees: (jsonSerialization['costRupees'] as num).toDouble(),
      requiresReturn: _is.BoolJsonExtension.fromJson(
        jsonSerialization['requiresReturn'],
      ),
      status: jsonSerialization['status'] == null
          ? null
          : _i02oesee.BorrowStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      notes: jsonSerialization['notes'] as String?,
      roomId: jsonSerialization['roomId'] as int?,
      borrowedAt: jsonSerialization['borrowedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['borrowedAt']),
      returnedAt: jsonSerialization['returnedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['returnedAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = BorrowItemTable();

  static const db = BorrowItemRepository._();

  @override
  int? id;

  /// Authenticated user ID of the product owner.
  _is.UuidValue ownerUserId;

  /// Display name snapshot of the owner.
  String ownerName;

  /// Friend's display name who borrowed the item.
  String borrowerName;

  /// Optional authenticated user ID of the friend, matched by email when known.
  _is.UuidValue? borrowerUserId;

  /// Optional lowercase email of the friend so it appears in their activity log.
  String? borrowerEmail;

  /// Short name of the borrowed item (e.g., "Pilot Pen", "USB-C Charger").
  String itemName;

  /// Cost entered by the owner in Indian Rupees (INR).
  double costRupees;

  /// Computed server-side: `true` when `costRupees > 5`.
  bool requiresReturn;

  /// Current state: `borrowed`, `returned`, or `kept` (when cost <= 5).
  _i02oesee.BorrowStatus status;

  /// Optional note (color, condition, or context).
  String? notes;

  /// Optional link to the room where this item was lent.
  int? roomId;

  /// UTC timestamp when the item was borrowed.
  DateTime borrowedAt;

  /// UTC timestamp when the owner marked the item returned.
  DateTime? returnedAt;

  /// UTC timestamp of the latest update.
  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [BorrowItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  BorrowItem copyWith({
    int? id,
    _is.UuidValue? ownerUserId,
    String? ownerName,
    String? borrowerName,
    _is.UuidValue? borrowerUserId = const _is.$UndefinedUuidValue(),
    String? borrowerEmail,
    String? itemName,
    double? costRupees,
    bool? requiresReturn,
    _i02oesee.BorrowStatus? status,
    String? notes,
    int? roomId,
    DateTime? borrowedAt,
    DateTime? returnedAt = const _is.$UndefinedDateTime(),
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BorrowItem',
      if (id != null) 'id': id,
      'ownerUserId': ownerUserId.toJson(),
      'ownerName': ownerName,
      'borrowerName': borrowerName,
      if (borrowerUserId != null) 'borrowerUserId': borrowerUserId?.toJson(),
      if (borrowerEmail != null) 'borrowerEmail': borrowerEmail,
      'itemName': itemName,
      'costRupees': costRupees,
      'requiresReturn': requiresReturn,
      'status': status.toJson(),
      if (notes != null) 'notes': notes,
      if (roomId != null) 'roomId': roomId,
      'borrowedAt': borrowedAt.toJson(),
      if (returnedAt != null) 'returnedAt': returnedAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BorrowItem',
      if (id != null) 'id': id,
      'ownerUserId': ownerUserId.toJson(),
      'ownerName': ownerName,
      'borrowerName': borrowerName,
      if (borrowerUserId != null) 'borrowerUserId': borrowerUserId?.toJson(),
      if (borrowerEmail != null) 'borrowerEmail': borrowerEmail,
      'itemName': itemName,
      'costRupees': costRupees,
      'requiresReturn': requiresReturn,
      'status': status.toJson(),
      if (notes != null) 'notes': notes,
      if (roomId != null) 'roomId': roomId,
      'borrowedAt': borrowedAt.toJson(),
      if (returnedAt != null) 'returnedAt': returnedAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static BorrowItemInclude include() {
    return BorrowItemInclude._();
  }

  static BorrowItemIncludeList includeList({
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    BorrowItemInclude? include,
  }) {
    return BorrowItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BorrowItemImpl extends BorrowItem {
  _BorrowItemImpl({
    int? id,
    required _is.UuidValue ownerUserId,
    required String ownerName,
    required String borrowerName,
    _is.UuidValue? borrowerUserId,
    String? borrowerEmail,
    required String itemName,
    required double costRupees,
    required bool requiresReturn,
    _i02oesee.BorrowStatus? status,
    String? notes,
    int? roomId,
    DateTime? borrowedAt,
    DateTime? returnedAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         ownerUserId: ownerUserId,
         ownerName: ownerName,
         borrowerName: borrowerName,
         borrowerUserId: borrowerUserId,
         borrowerEmail: borrowerEmail,
         itemName: itemName,
         costRupees: costRupees,
         requiresReturn: requiresReturn,
         status: status,
         notes: notes,
         roomId: roomId,
         borrowedAt: borrowedAt,
         returnedAt: returnedAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [BorrowItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  BorrowItem copyWith({
    Object? id = _Undefined,
    _is.UuidValue? ownerUserId,
    String? ownerName,
    String? borrowerName,
    _is.UuidValue? borrowerUserId = const _is.$UndefinedUuidValue(),
    Object? borrowerEmail = _Undefined,
    String? itemName,
    double? costRupees,
    bool? requiresReturn,
    _i02oesee.BorrowStatus? status,
    Object? notes = _Undefined,
    Object? roomId = _Undefined,
    DateTime? borrowedAt,
    DateTime? returnedAt = const _is.$UndefinedDateTime(),
    DateTime? updatedAt,
  }) {
    return BorrowItem(
      id: id is int? ? id : this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      ownerName: ownerName ?? this.ownerName,
      borrowerName: borrowerName ?? this.borrowerName,
      borrowerUserId: borrowerUserId is _is.UndefinedSentinel
          ? this.borrowerUserId
          : borrowerUserId,
      borrowerEmail: borrowerEmail is String?
          ? borrowerEmail
          : this.borrowerEmail,
      itemName: itemName ?? this.itemName,
      costRupees: costRupees ?? this.costRupees,
      requiresReturn: requiresReturn ?? this.requiresReturn,
      status: status ?? this.status,
      notes: notes is String? ? notes : this.notes,
      roomId: roomId is int? ? roomId : this.roomId,
      borrowedAt: borrowedAt ?? this.borrowedAt,
      returnedAt: returnedAt is _is.UndefinedSentinel
          ? this.returnedAt
          : returnedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BorrowItemUpdateTable extends _is.UpdateTable<BorrowItemTable> {
  BorrowItemUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> ownerUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.ownerUserId,
    value,
  );

  _is.ColumnValue<String, String> ownerName(String value) => _is.ColumnValue(
    table.ownerName,
    value,
  );

  _is.ColumnValue<String, String> borrowerName(String value) => _is.ColumnValue(
    table.borrowerName,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> borrowerUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.borrowerUserId,
    value,
  );

  _is.ColumnValue<String, String> borrowerEmail(String? value) =>
      _is.ColumnValue(
        table.borrowerEmail,
        value,
      );

  _is.ColumnValue<String, String> itemName(String value) => _is.ColumnValue(
    table.itemName,
    value,
  );

  _is.ColumnValue<double, double> costRupees(double value) => _is.ColumnValue(
    table.costRupees,
    value,
  );

  _is.ColumnValue<bool, bool> requiresReturn(bool value) => _is.ColumnValue(
    table.requiresReturn,
    value,
  );

  _is.ColumnValue<_i02oesee.BorrowStatus, _i02oesee.BorrowStatus> status(
    _i02oesee.BorrowStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> notes(String? value) => _is.ColumnValue(
    table.notes,
    value,
  );

  _is.ColumnValue<int, int> roomId(int? value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> borrowedAt(DateTime value) =>
      _is.ColumnValue(
        table.borrowedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> returnedAt(DateTime? value) =>
      _is.ColumnValue(
        table.returnedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class BorrowItemTable extends _is.Table<int?> {
  BorrowItemTable({super.tableRelation}) : super(tableName: 'borrow_item') {
    updateTable = BorrowItemUpdateTable(this);
    ownerUserId = _is.ColumnUuid(
      'ownerUserId',
      this,
    );
    ownerName = _is.ColumnString(
      'ownerName',
      this,
    );
    borrowerName = _is.ColumnString(
      'borrowerName',
      this,
    );
    borrowerUserId = _is.ColumnUuid(
      'borrowerUserId',
      this,
    );
    borrowerEmail = _is.ColumnString(
      'borrowerEmail',
      this,
    );
    itemName = _is.ColumnString(
      'itemName',
      this,
    );
    costRupees = _is.ColumnDouble(
      'costRupees',
      this,
    );
    requiresReturn = _is.ColumnBool(
      'requiresReturn',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    notes = _is.ColumnString(
      'notes',
      this,
    );
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    borrowedAt = _is.ColumnDateTime(
      'borrowedAt',
      this,
      hasDefault: true,
    );
    returnedAt = _is.ColumnDateTime(
      'returnedAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final BorrowItemUpdateTable updateTable;

  /// Authenticated user ID of the product owner.
  late final _is.ColumnUuid ownerUserId;

  /// Display name snapshot of the owner.
  late final _is.ColumnString ownerName;

  /// Friend's display name who borrowed the item.
  late final _is.ColumnString borrowerName;

  /// Optional authenticated user ID of the friend, matched by email when known.
  late final _is.ColumnUuid borrowerUserId;

  /// Optional lowercase email of the friend so it appears in their activity log.
  late final _is.ColumnString borrowerEmail;

  /// Short name of the borrowed item (e.g., "Pilot Pen", "USB-C Charger").
  late final _is.ColumnString itemName;

  /// Cost entered by the owner in Indian Rupees (INR).
  late final _is.ColumnDouble costRupees;

  /// Computed server-side: `true` when `costRupees > 5`.
  late final _is.ColumnBool requiresReturn;

  /// Current state: `borrowed`, `returned`, or `kept` (when cost <= 5).
  late final _is.ColumnEnum<_i02oesee.BorrowStatus> status;

  /// Optional note (color, condition, or context).
  late final _is.ColumnString notes;

  /// Optional link to the room where this item was lent.
  late final _is.ColumnInt roomId;

  /// UTC timestamp when the item was borrowed.
  late final _is.ColumnDateTime borrowedAt;

  /// UTC timestamp when the owner marked the item returned.
  late final _is.ColumnDateTime returnedAt;

  /// UTC timestamp of the latest update.
  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerUserId,
    ownerName,
    borrowerName,
    borrowerUserId,
    borrowerEmail,
    itemName,
    costRupees,
    requiresReturn,
    status,
    notes,
    roomId,
    borrowedAt,
    returnedAt,
    updatedAt,
  ];
}

class BorrowItemInclude extends _is.IncludeObject {
  BorrowItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => BorrowItem.t;
}

class BorrowItemIncludeList extends _is.IncludeList {
  BorrowItemIncludeList._({
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BorrowItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => BorrowItem.t;
}

class BorrowItemRepository {
  const BorrowItemRepository._();

  /// Returns a list of [BorrowItem]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<BorrowItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BorrowItem>(
      where: where?.call(BorrowItem.t),
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [BorrowItem]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `BorrowItem.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<BorrowItem>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<BorrowItem>(
      where: where?.call(BorrowItem.t),
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [BorrowItem] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<BorrowItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    int? offset,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BorrowItem>(
      where: where?.call(BorrowItem.t),
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BorrowItem] by its [id] or null if no such row exists.
  Future<BorrowItem?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BorrowItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BorrowItem]s in the list and returns the inserted rows.
  ///
  /// The returned [BorrowItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> insert(
    _is.DatabaseSession session,
    List<BorrowItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<BorrowItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [BorrowItem] and returns the inserted row.
  ///
  /// The returned [BorrowItem] will have its `id` field set.
  Future<BorrowItem> insertRow(
    _is.DatabaseSession session,
    BorrowItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<BorrowItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [BorrowItem]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [BorrowItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> upsert(
    _is.DatabaseSession session,
    List<BorrowItem> rows, {
    required _is.ColumnSelections<BorrowItemTable> conflictColumns,
    _is.ColumnSelections<BorrowItemTable>? updateColumns,
    _is.WhereExpressionBuilder<BorrowItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<BorrowItem>(
      rows,
      conflictColumns: conflictColumns(BorrowItem.t),
      updateColumns: updateColumns?.call(BorrowItem.t),
      updateWhere: updateWhere?.call(BorrowItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [BorrowItem] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [BorrowItem] will have its `id` field set.
  Future<BorrowItem?> upsertRow(
    _is.DatabaseSession session,
    BorrowItem row, {
    required _is.ColumnSelections<BorrowItemTable> conflictColumns,
    _is.ColumnSelections<BorrowItemTable>? updateColumns,
    _is.WhereExpressionBuilder<BorrowItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<BorrowItem>(
      row,
      conflictColumns: conflictColumns(BorrowItem.t),
      updateColumns: updateColumns?.call(BorrowItem.t),
      updateWhere: updateWhere?.call(BorrowItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [BorrowItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> update(
    _is.DatabaseSession session,
    List<BorrowItem> rows, {
    _is.ColumnSelections<BorrowItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<BorrowItem>(
      rows,
      columns: columns?.call(BorrowItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [BorrowItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BorrowItem> updateRow(
    _is.DatabaseSession session,
    BorrowItem row, {
    _is.ColumnSelections<BorrowItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<BorrowItem>(
      row,
      columns: columns?.call(BorrowItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BorrowItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BorrowItem?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<BorrowItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<BorrowItem>(
      id,
      columnValues: columnValues(BorrowItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BorrowItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BorrowItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BorrowItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<BorrowItem>(
      columnValues: columnValues(BorrowItem.t.updateTable),
      where: where(BorrowItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [BorrowItem]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> delete(
    _is.DatabaseSession session,
    List<BorrowItem> rows, {
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<BorrowItem>(
      rows,
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [BorrowItem].
  Future<BorrowItem> deleteRow(
    _is.DatabaseSession session,
    BorrowItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BorrowItem>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BorrowItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BorrowItemTable> where,
    _is.OrderByBuilder<BorrowItemTable>? orderBy,
    _is.OrderByListBuilder<BorrowItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<BorrowItem>(
      where: where(BorrowItem.t),
      orderBy: orderBy?.call(BorrowItem.t),
      orderByList: orderByList?.call(BorrowItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BorrowItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<BorrowItem>(
      where: where?.call(BorrowItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BorrowItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BorrowItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BorrowItem>(
      where: where(BorrowItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
