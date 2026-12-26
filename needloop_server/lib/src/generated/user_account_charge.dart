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

/// Immutable charge entry automatically appended to a friend's account when an
/// item costing above ₹5 is not returned.
///
/// `amountRupees` always equals the exact `costRupees` entered by the owner.
abstract class UserAccountCharge
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  UserAccountCharge._({
    this.id,
    required this.borrowItemId,
    this.debtorUserId,
    this.debtorEmail,
    required this.debtorName,
    required this.ownerUserId,
    required this.ownerName,
    required this.itemName,
    required this.amountRupees,
    required this.reason,
    bool? isSettled,
    DateTime? createdAt,
    this.settledAt,
  }) : isSettled = isSettled ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory UserAccountCharge({
    int? id,
    required int borrowItemId,
    _is.UuidValue? debtorUserId,
    String? debtorEmail,
    required String debtorName,
    required _is.UuidValue ownerUserId,
    required String ownerName,
    required String itemName,
    required double amountRupees,
    required String reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt,
  }) = _UserAccountChargeImpl;

  factory UserAccountCharge.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserAccountCharge(
      id: jsonSerialization['id'] as int?,
      borrowItemId: jsonSerialization['borrowItemId'] as int,
      debtorUserId: jsonSerialization['debtorUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['debtorUserId'],
            ),
      debtorEmail: jsonSerialization['debtorEmail'] as String?,
      debtorName: jsonSerialization['debtorName'] as String,
      ownerUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['ownerUserId'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      itemName: jsonSerialization['itemName'] as String,
      amountRupees: (jsonSerialization['amountRupees'] as num).toDouble(),
      reason: jsonSerialization['reason'] as String,
      isSettled: jsonSerialization['isSettled'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isSettled']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      settledAt: jsonSerialization['settledAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['settledAt']),
    );
  }

  static final t = UserAccountChargeTable();

  static const db = UserAccountChargeRepository._();

  @override
  int? id;

  /// Linked borrow record (unique so an item can never be double-charged).
  int borrowItemId;

  /// Friend's authenticated user ID if matched.
  _is.UuidValue? debtorUserId;

  /// Friend's lowercase email for automatic linking on sign-in.
  String? debtorEmail;

  /// Friend's display name snapshot.
  String debtorName;

  /// Product owner's authenticated user ID.
  _is.UuidValue ownerUserId;

  /// Product owner's display name snapshot.
  String ownerName;

  /// Exact item name charged.
  String itemName;

  /// Exact product cost in INR (never random).
  double amountRupees;

  /// Explanation recorded when charged (overdue or unable to return).
  String reason;

  /// Whether the owner has confirmed payment/settlement of this charge.
  bool isSettled;

  /// UTC timestamp when the charge was automatically added.
  DateTime createdAt;

  /// UTC timestamp when marked settled/paid.
  DateTime? settledAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [UserAccountCharge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  UserAccountCharge copyWith({
    int? id,
    int? borrowItemId,
    _is.UuidValue? debtorUserId = const _is.$UndefinedUuidValue(),
    String? debtorEmail,
    String? debtorName,
    _is.UuidValue? ownerUserId,
    String? ownerName,
    String? itemName,
    double? amountRupees,
    String? reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserAccountCharge',
      if (id != null) 'id': id,
      'borrowItemId': borrowItemId,
      if (debtorUserId != null) 'debtorUserId': debtorUserId?.toJson(),
      if (debtorEmail != null) 'debtorEmail': debtorEmail,
      'debtorName': debtorName,
      'ownerUserId': ownerUserId.toJson(),
      'ownerName': ownerName,
      'itemName': itemName,
      'amountRupees': amountRupees,
      'reason': reason,
      'isSettled': isSettled,
      'createdAt': createdAt.toJson(),
      if (settledAt != null) 'settledAt': settledAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserAccountCharge',
      if (id != null) 'id': id,
      'borrowItemId': borrowItemId,
      if (debtorUserId != null) 'debtorUserId': debtorUserId?.toJson(),
      if (debtorEmail != null) 'debtorEmail': debtorEmail,
      'debtorName': debtorName,
      'ownerUserId': ownerUserId.toJson(),
      'ownerName': ownerName,
      'itemName': itemName,
      'amountRupees': amountRupees,
      'reason': reason,
      'isSettled': isSettled,
      'createdAt': createdAt.toJson(),
      if (settledAt != null) 'settledAt': settledAt?.toJson(),
    };
  }

  static UserAccountChargeInclude include() {
    return UserAccountChargeInclude._();
  }

  static UserAccountChargeIncludeList includeList({
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    UserAccountChargeInclude? include,
  }) {
    return UserAccountChargeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserAccountChargeImpl extends UserAccountCharge {
  _UserAccountChargeImpl({
    int? id,
    required int borrowItemId,
    _is.UuidValue? debtorUserId,
    String? debtorEmail,
    required String debtorName,
    required _is.UuidValue ownerUserId,
    required String ownerName,
    required String itemName,
    required double amountRupees,
    required String reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt,
  }) : super._(
         id: id,
         borrowItemId: borrowItemId,
         debtorUserId: debtorUserId,
         debtorEmail: debtorEmail,
         debtorName: debtorName,
         ownerUserId: ownerUserId,
         ownerName: ownerName,
         itemName: itemName,
         amountRupees: amountRupees,
         reason: reason,
         isSettled: isSettled,
         createdAt: createdAt,
         settledAt: settledAt,
       );

  /// Returns a shallow copy of this [UserAccountCharge]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  UserAccountCharge copyWith({
    Object? id = _Undefined,
    int? borrowItemId,
    _is.UuidValue? debtorUserId = const _is.$UndefinedUuidValue(),
    Object? debtorEmail = _Undefined,
    String? debtorName,
    _is.UuidValue? ownerUserId,
    String? ownerName,
    String? itemName,
    double? amountRupees,
    String? reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt = const _is.$UndefinedDateTime(),
  }) {
    return UserAccountCharge(
      id: id is int? ? id : this.id,
      borrowItemId: borrowItemId ?? this.borrowItemId,
      debtorUserId: debtorUserId is _is.UndefinedSentinel
          ? this.debtorUserId
          : debtorUserId,
      debtorEmail: debtorEmail is String? ? debtorEmail : this.debtorEmail,
      debtorName: debtorName ?? this.debtorName,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      ownerName: ownerName ?? this.ownerName,
      itemName: itemName ?? this.itemName,
      amountRupees: amountRupees ?? this.amountRupees,
      reason: reason ?? this.reason,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
      settledAt: settledAt is _is.UndefinedSentinel
          ? this.settledAt
          : settledAt,
    );
  }
}

class UserAccountChargeUpdateTable
    extends _is.UpdateTable<UserAccountChargeTable> {
  UserAccountChargeUpdateTable(super.table);

  _is.ColumnValue<int, int> borrowItemId(int value) => _is.ColumnValue(
    table.borrowItemId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> debtorUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.debtorUserId,
    value,
  );

  _is.ColumnValue<String, String> debtorEmail(String? value) => _is.ColumnValue(
    table.debtorEmail,
    value,
  );

  _is.ColumnValue<String, String> debtorName(String value) => _is.ColumnValue(
    table.debtorName,
    value,
  );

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

  _is.ColumnValue<String, String> itemName(String value) => _is.ColumnValue(
    table.itemName,
    value,
  );

  _is.ColumnValue<double, double> amountRupees(double value) => _is.ColumnValue(
    table.amountRupees,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<bool, bool> isSettled(bool value) => _is.ColumnValue(
    table.isSettled,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> settledAt(DateTime? value) =>
      _is.ColumnValue(
        table.settledAt,
        value,
      );
}

class UserAccountChargeTable extends _is.Table<int?> {
  UserAccountChargeTable({super.tableRelation})
    : super(tableName: 'user_account_charge') {
    updateTable = UserAccountChargeUpdateTable(this);
    borrowItemId = _is.ColumnInt(
      'borrowItemId',
      this,
    );
    debtorUserId = _is.ColumnUuid(
      'debtorUserId',
      this,
    );
    debtorEmail = _is.ColumnString(
      'debtorEmail',
      this,
    );
    debtorName = _is.ColumnString(
      'debtorName',
      this,
    );
    ownerUserId = _is.ColumnUuid(
      'ownerUserId',
      this,
    );
    ownerName = _is.ColumnString(
      'ownerName',
      this,
    );
    itemName = _is.ColumnString(
      'itemName',
      this,
    );
    amountRupees = _is.ColumnDouble(
      'amountRupees',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    isSettled = _is.ColumnBool(
      'isSettled',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    settledAt = _is.ColumnDateTime(
      'settledAt',
      this,
    );
  }

  late final UserAccountChargeUpdateTable updateTable;

  /// Linked borrow record (unique so an item can never be double-charged).
  late final _is.ColumnInt borrowItemId;

  /// Friend's authenticated user ID if matched.
  late final _is.ColumnUuid debtorUserId;

  /// Friend's lowercase email for automatic linking on sign-in.
  late final _is.ColumnString debtorEmail;

  /// Friend's display name snapshot.
  late final _is.ColumnString debtorName;

  /// Product owner's authenticated user ID.
  late final _is.ColumnUuid ownerUserId;

  /// Product owner's display name snapshot.
  late final _is.ColumnString ownerName;

  /// Exact item name charged.
  late final _is.ColumnString itemName;

  /// Exact product cost in INR (never random).
  late final _is.ColumnDouble amountRupees;

  /// Explanation recorded when charged (overdue or unable to return).
  late final _is.ColumnString reason;

  /// Whether the owner has confirmed payment/settlement of this charge.
  late final _is.ColumnBool isSettled;

  /// UTC timestamp when the charge was automatically added.
  late final _is.ColumnDateTime createdAt;

  /// UTC timestamp when marked settled/paid.
  late final _is.ColumnDateTime settledAt;

  @override
  List<_is.Column> get columns => [
    id,
    borrowItemId,
    debtorUserId,
    debtorEmail,
    debtorName,
    ownerUserId,
    ownerName,
    itemName,
    amountRupees,
    reason,
    isSettled,
    createdAt,
    settledAt,
  ];
}

class UserAccountChargeInclude extends _is.IncludeObject {
  UserAccountChargeInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => UserAccountCharge.t;
}

class UserAccountChargeIncludeList extends _is.IncludeList {
  UserAccountChargeIncludeList._({
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UserAccountCharge.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => UserAccountCharge.t;
}

class UserAccountChargeRepository {
  const UserAccountChargeRepository._();

  /// Returns a list of [UserAccountCharge]s matching the given query parameters.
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
  Future<List<UserAccountCharge>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UserAccountCharge>(
      where: where?.call(UserAccountCharge.t),
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UserAccountCharge]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UserAccountCharge.t`.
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
  _ida.Stream<List<UserAccountCharge>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UserAccountCharge>(
      where: where?.call(UserAccountCharge.t),
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UserAccountCharge] matching the given query parameters.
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
  Future<UserAccountCharge?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    int? offset,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UserAccountCharge>(
      where: where?.call(UserAccountCharge.t),
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UserAccountCharge] by its [id] or null if no such row exists.
  Future<UserAccountCharge?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UserAccountCharge>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UserAccountCharge]s in the list and returns the inserted rows.
  ///
  /// The returned [UserAccountCharge]s will have their `id` fields set.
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
  Future<List<UserAccountCharge>> insert(
    _is.DatabaseSession session,
    List<UserAccountCharge> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UserAccountCharge>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UserAccountCharge] and returns the inserted row.
  ///
  /// The returned [UserAccountCharge] will have its `id` field set.
  Future<UserAccountCharge> insertRow(
    _is.DatabaseSession session,
    UserAccountCharge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<UserAccountCharge>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UserAccountCharge]s in the list and returns the resulting rows.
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
  /// The returned [UserAccountCharge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserAccountCharge>> upsert(
    _is.DatabaseSession session,
    List<UserAccountCharge> rows, {
    required _is.ColumnSelections<UserAccountChargeTable> conflictColumns,
    _is.ColumnSelections<UserAccountChargeTable>? updateColumns,
    _is.WhereExpressionBuilder<UserAccountChargeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UserAccountCharge>(
      rows,
      conflictColumns: conflictColumns(UserAccountCharge.t),
      updateColumns: updateColumns?.call(UserAccountCharge.t),
      updateWhere: updateWhere?.call(UserAccountCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UserAccountCharge] and returns the resulting row.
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
  /// The returned [UserAccountCharge] will have its `id` field set.
  Future<UserAccountCharge?> upsertRow(
    _is.DatabaseSession session,
    UserAccountCharge row, {
    required _is.ColumnSelections<UserAccountChargeTable> conflictColumns,
    _is.ColumnSelections<UserAccountChargeTable>? updateColumns,
    _is.WhereExpressionBuilder<UserAccountChargeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UserAccountCharge>(
      row,
      conflictColumns: conflictColumns(UserAccountCharge.t),
      updateColumns: updateColumns?.call(UserAccountCharge.t),
      updateWhere: updateWhere?.call(UserAccountCharge.t),
      transaction: transaction,
    );
  }

  /// Updates all [UserAccountCharge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserAccountCharge>> update(
    _is.DatabaseSession session,
    List<UserAccountCharge> rows, {
    _is.ColumnSelections<UserAccountChargeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UserAccountCharge>(
      rows,
      columns: columns?.call(UserAccountCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UserAccountCharge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UserAccountCharge> updateRow(
    _is.DatabaseSession session,
    UserAccountCharge row, {
    _is.ColumnSelections<UserAccountChargeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<UserAccountCharge>(
      row,
      columns: columns?.call(UserAccountCharge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UserAccountCharge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UserAccountCharge?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<UserAccountChargeUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<UserAccountCharge>(
      id,
      columnValues: columnValues(UserAccountCharge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UserAccountCharge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserAccountCharge>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UserAccountChargeUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<UserAccountChargeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UserAccountCharge>(
      columnValues: columnValues(UserAccountCharge.t.updateTable),
      where: where(UserAccountCharge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UserAccountCharge]s in the list and returns the deleted rows.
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
  Future<List<UserAccountCharge>> delete(
    _is.DatabaseSession session,
    List<UserAccountCharge> rows, {
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UserAccountCharge>(
      rows,
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UserAccountCharge].
  Future<UserAccountCharge> deleteRow(
    _is.DatabaseSession session,
    UserAccountCharge row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UserAccountCharge>(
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
  Future<List<UserAccountCharge>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserAccountChargeTable> where,
    _is.OrderByBuilder<UserAccountChargeTable>? orderBy,
    _is.OrderByListBuilder<UserAccountChargeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UserAccountCharge>(
      where: where(UserAccountCharge.t),
      orderBy: orderBy?.call(UserAccountCharge.t),
      orderByList: orderByList?.call(UserAccountCharge.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserAccountChargeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<UserAccountCharge>(
      where: where?.call(UserAccountCharge.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UserAccountCharge] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserAccountChargeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UserAccountCharge>(
      where: where(UserAccountCharge.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
