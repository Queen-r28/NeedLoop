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
import 'help_request_category.dart' as _iznyzasn;
import 'help_request_status.dart' as _i5wnq83m;
import 'help_request_urgency.dart' as _iha74dap;

/// An immediate need or help request broadcast inside a room.
abstract class HelpRequest
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  HelpRequest._({
    this.id,
    required this.roomId,
    required this.authorId,
    required this.authorName,
    required this.title,
    this.locationHint,
    _iznyzasn.HelpRequestCategory? category,
    _iha74dap.HelpRequestUrgency? urgency,
    _i5wnq83m.HelpRequestStatus? status,
    this.claimedByParticipantId,
    this.claimedByNickname,
    DateTime? createdAt,
    this.claimedAt,
    this.resolvedAt,
    DateTime? updatedAt,
  }) : category = category ?? _iznyzasn.HelpRequestCategory.other,
       urgency = urgency ?? _iha74dap.HelpRequestUrgency.normal,
       status = status ?? _i5wnq83m.HelpRequestStatus.open,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory HelpRequest({
    int? id,
    required int roomId,
    required int authorId,
    required String authorName,
    required String title,
    String? locationHint,
    _iznyzasn.HelpRequestCategory? category,
    _iha74dap.HelpRequestUrgency? urgency,
    _i5wnq83m.HelpRequestStatus? status,
    int? claimedByParticipantId,
    String? claimedByNickname,
    DateTime? createdAt,
    DateTime? claimedAt,
    DateTime? resolvedAt,
    DateTime? updatedAt,
  }) = _HelpRequestImpl;

  factory HelpRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return HelpRequest(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      authorId: jsonSerialization['authorId'] as int,
      authorName: jsonSerialization['authorName'] as String,
      title: jsonSerialization['title'] as String,
      locationHint: jsonSerialization['locationHint'] as String?,
      category: jsonSerialization['category'] == null
          ? null
          : _iznyzasn.HelpRequestCategory.fromJson(
              (jsonSerialization['category'] as String),
            ),
      urgency: jsonSerialization['urgency'] == null
          ? null
          : _iha74dap.HelpRequestUrgency.fromJson(
              (jsonSerialization['urgency'] as String),
            ),
      status: jsonSerialization['status'] == null
          ? null
          : _i5wnq83m.HelpRequestStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      claimedByParticipantId:
          jsonSerialization['claimedByParticipantId'] as int?,
      claimedByNickname: jsonSerialization['claimedByNickname'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      claimedAt: jsonSerialization['claimedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['claimedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['resolvedAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = HelpRequestTable();

  static const db = HelpRequestRepository._();

  @override
  int? id;

  /// Foreign key to the room where the request was posted.
  int roomId;

  /// Foreign key to the participant who posted the request.
  int authorId;

  /// Display nickname snapshot of the requester for fast board rendering.
  String authorName;

  /// Concise title describing what the requester needs.
  String title;

  /// Optional spot, table, or zone hint inside the room.
  String? locationHint;

  /// Optional category tag for quick scanning.
  _iznyzasn.HelpRequestCategory category;

  /// Urgency level (normal or urgent).
  _iha74dap.HelpRequestUrgency urgency;

  /// Current lifecycle state (defaults to open).
  _i5wnq83m.HelpRequestStatus status;

  /// Participant who claimed this request, if any.
  int? claimedByParticipantId;

  /// Display nickname snapshot of the participant who claimed this request.
  String? claimedByNickname;

  /// UTC timestamp when the request was posted.
  DateTime createdAt;

  /// UTC timestamp when the request was claimed.
  DateTime? claimedAt;

  /// UTC timestamp when the request was resolved.
  DateTime? resolvedAt;

  /// UTC timestamp of the latest status or detail update.
  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [HelpRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HelpRequest copyWith({
    int? id,
    int? roomId,
    int? authorId,
    String? authorName,
    String? title,
    String? locationHint,
    _iznyzasn.HelpRequestCategory? category,
    _iha74dap.HelpRequestUrgency? urgency,
    _i5wnq83m.HelpRequestStatus? status,
    int? claimedByParticipantId,
    String? claimedByNickname,
    DateTime? createdAt,
    DateTime? claimedAt = const _is.$UndefinedDateTime(),
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HelpRequest',
      if (id != null) 'id': id,
      'roomId': roomId,
      'authorId': authorId,
      'authorName': authorName,
      'title': title,
      if (locationHint != null) 'locationHint': locationHint,
      'category': category.toJson(),
      'urgency': urgency.toJson(),
      'status': status.toJson(),
      if (claimedByParticipantId != null)
        'claimedByParticipantId': claimedByParticipantId,
      if (claimedByNickname != null) 'claimedByNickname': claimedByNickname,
      'createdAt': createdAt.toJson(),
      if (claimedAt != null) 'claimedAt': claimedAt?.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HelpRequest',
      if (id != null) 'id': id,
      'roomId': roomId,
      'authorId': authorId,
      'authorName': authorName,
      'title': title,
      if (locationHint != null) 'locationHint': locationHint,
      'category': category.toJson(),
      'urgency': urgency.toJson(),
      'status': status.toJson(),
      if (claimedByParticipantId != null)
        'claimedByParticipantId': claimedByParticipantId,
      if (claimedByNickname != null) 'claimedByNickname': claimedByNickname,
      'createdAt': createdAt.toJson(),
      if (claimedAt != null) 'claimedAt': claimedAt?.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static HelpRequestInclude include() {
    return HelpRequestInclude._();
  }

  static HelpRequestIncludeList includeList({
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    HelpRequestInclude? include,
  }) {
    return HelpRequestIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HelpRequestImpl extends HelpRequest {
  _HelpRequestImpl({
    int? id,
    required int roomId,
    required int authorId,
    required String authorName,
    required String title,
    String? locationHint,
    _iznyzasn.HelpRequestCategory? category,
    _iha74dap.HelpRequestUrgency? urgency,
    _i5wnq83m.HelpRequestStatus? status,
    int? claimedByParticipantId,
    String? claimedByNickname,
    DateTime? createdAt,
    DateTime? claimedAt,
    DateTime? resolvedAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         authorId: authorId,
         authorName: authorName,
         title: title,
         locationHint: locationHint,
         category: category,
         urgency: urgency,
         status: status,
         claimedByParticipantId: claimedByParticipantId,
         claimedByNickname: claimedByNickname,
         createdAt: createdAt,
         claimedAt: claimedAt,
         resolvedAt: resolvedAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [HelpRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  HelpRequest copyWith({
    Object? id = _Undefined,
    int? roomId,
    int? authorId,
    String? authorName,
    String? title,
    Object? locationHint = _Undefined,
    _iznyzasn.HelpRequestCategory? category,
    _iha74dap.HelpRequestUrgency? urgency,
    _i5wnq83m.HelpRequestStatus? status,
    Object? claimedByParticipantId = _Undefined,
    Object? claimedByNickname = _Undefined,
    DateTime? createdAt,
    DateTime? claimedAt = const _is.$UndefinedDateTime(),
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? updatedAt,
  }) {
    return HelpRequest(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      locationHint: locationHint is String? ? locationHint : this.locationHint,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      claimedByParticipantId: claimedByParticipantId is int?
          ? claimedByParticipantId
          : this.claimedByParticipantId,
      claimedByNickname: claimedByNickname is String?
          ? claimedByNickname
          : this.claimedByNickname,
      createdAt: createdAt ?? this.createdAt,
      claimedAt: claimedAt is _is.UndefinedSentinel
          ? this.claimedAt
          : claimedAt,
      resolvedAt: resolvedAt is _is.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class HelpRequestUpdateTable extends _is.UpdateTable<HelpRequestTable> {
  HelpRequestUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> authorId(int value) => _is.ColumnValue(
    table.authorId,
    value,
  );

  _is.ColumnValue<String, String> authorName(String value) => _is.ColumnValue(
    table.authorName,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> locationHint(String? value) =>
      _is.ColumnValue(
        table.locationHint,
        value,
      );

  _is.ColumnValue<_iznyzasn.HelpRequestCategory, _iznyzasn.HelpRequestCategory>
  category(_iznyzasn.HelpRequestCategory value) => _is.ColumnValue(
    table.category,
    value,
  );

  _is.ColumnValue<_iha74dap.HelpRequestUrgency, _iha74dap.HelpRequestUrgency>
  urgency(_iha74dap.HelpRequestUrgency value) => _is.ColumnValue(
    table.urgency,
    value,
  );

  _is.ColumnValue<_i5wnq83m.HelpRequestStatus, _i5wnq83m.HelpRequestStatus>
  status(_i5wnq83m.HelpRequestStatus value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<int, int> claimedByParticipantId(int? value) =>
      _is.ColumnValue(
        table.claimedByParticipantId,
        value,
      );

  _is.ColumnValue<String, String> claimedByNickname(String? value) =>
      _is.ColumnValue(
        table.claimedByNickname,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> claimedAt(DateTime? value) =>
      _is.ColumnValue(
        table.claimedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> resolvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.resolvedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class HelpRequestTable extends _is.Table<int?> {
  HelpRequestTable({super.tableRelation}) : super(tableName: 'help_request') {
    updateTable = HelpRequestUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    authorId = _is.ColumnInt(
      'authorId',
      this,
    );
    authorName = _is.ColumnString(
      'authorName',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    locationHint = _is.ColumnString(
      'locationHint',
      this,
    );
    category = _is.ColumnEnum(
      'category',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    urgency = _is.ColumnEnum(
      'urgency',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    claimedByParticipantId = _is.ColumnInt(
      'claimedByParticipantId',
      this,
    );
    claimedByNickname = _is.ColumnString(
      'claimedByNickname',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    claimedAt = _is.ColumnDateTime(
      'claimedAt',
      this,
    );
    resolvedAt = _is.ColumnDateTime(
      'resolvedAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final HelpRequestUpdateTable updateTable;

  /// Foreign key to the room where the request was posted.
  late final _is.ColumnInt roomId;

  /// Foreign key to the participant who posted the request.
  late final _is.ColumnInt authorId;

  /// Display nickname snapshot of the requester for fast board rendering.
  late final _is.ColumnString authorName;

  /// Concise title describing what the requester needs.
  late final _is.ColumnString title;

  /// Optional spot, table, or zone hint inside the room.
  late final _is.ColumnString locationHint;

  /// Optional category tag for quick scanning.
  late final _is.ColumnEnum<_iznyzasn.HelpRequestCategory> category;

  /// Urgency level (normal or urgent).
  late final _is.ColumnEnum<_iha74dap.HelpRequestUrgency> urgency;

  /// Current lifecycle state (defaults to open).
  late final _is.ColumnEnum<_i5wnq83m.HelpRequestStatus> status;

  /// Participant who claimed this request, if any.
  late final _is.ColumnInt claimedByParticipantId;

  /// Display nickname snapshot of the participant who claimed this request.
  late final _is.ColumnString claimedByNickname;

  /// UTC timestamp when the request was posted.
  late final _is.ColumnDateTime createdAt;

  /// UTC timestamp when the request was claimed.
  late final _is.ColumnDateTime claimedAt;

  /// UTC timestamp when the request was resolved.
  late final _is.ColumnDateTime resolvedAt;

  /// UTC timestamp of the latest status or detail update.
  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    authorId,
    authorName,
    title,
    locationHint,
    category,
    urgency,
    status,
    claimedByParticipantId,
    claimedByNickname,
    createdAt,
    claimedAt,
    resolvedAt,
    updatedAt,
  ];
}

class HelpRequestInclude extends _is.IncludeObject {
  HelpRequestInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => HelpRequest.t;
}

class HelpRequestIncludeList extends _is.IncludeList {
  HelpRequestIncludeList._({
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HelpRequest.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => HelpRequest.t;
}

class HelpRequestRepository {
  const HelpRequestRepository._();

  /// Returns a list of [HelpRequest]s matching the given query parameters.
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
  Future<List<HelpRequest>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HelpRequest>(
      where: where?.call(HelpRequest.t),
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HelpRequest]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `HelpRequest.t`.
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
  _ida.Stream<List<HelpRequest>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HelpRequest>(
      where: where?.call(HelpRequest.t),
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HelpRequest] matching the given query parameters.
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
  Future<HelpRequest?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    int? offset,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HelpRequest>(
      where: where?.call(HelpRequest.t),
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HelpRequest] by its [id] or null if no such row exists.
  Future<HelpRequest?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HelpRequest>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HelpRequest]s in the list and returns the inserted rows.
  ///
  /// The returned [HelpRequest]s will have their `id` fields set.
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
  Future<List<HelpRequest>> insert(
    _is.DatabaseSession session,
    List<HelpRequest> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HelpRequest>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HelpRequest] and returns the inserted row.
  ///
  /// The returned [HelpRequest] will have its `id` field set.
  Future<HelpRequest> insertRow(
    _is.DatabaseSession session,
    HelpRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<HelpRequest>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [HelpRequest]s in the list and returns the resulting rows.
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
  /// The returned [HelpRequest]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HelpRequest>> upsert(
    _is.DatabaseSession session,
    List<HelpRequest> rows, {
    required _is.ColumnSelections<HelpRequestTable> conflictColumns,
    _is.ColumnSelections<HelpRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<HelpRequestTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HelpRequest>(
      rows,
      conflictColumns: conflictColumns(HelpRequest.t),
      updateColumns: updateColumns?.call(HelpRequest.t),
      updateWhere: updateWhere?.call(HelpRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HelpRequest] and returns the resulting row.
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
  /// The returned [HelpRequest] will have its `id` field set.
  Future<HelpRequest?> upsertRow(
    _is.DatabaseSession session,
    HelpRequest row, {
    required _is.ColumnSelections<HelpRequestTable> conflictColumns,
    _is.ColumnSelections<HelpRequestTable>? updateColumns,
    _is.WhereExpressionBuilder<HelpRequestTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HelpRequest>(
      row,
      conflictColumns: conflictColumns(HelpRequest.t),
      updateColumns: updateColumns?.call(HelpRequest.t),
      updateWhere: updateWhere?.call(HelpRequest.t),
      transaction: transaction,
    );
  }

  /// Updates all [HelpRequest]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HelpRequest>> update(
    _is.DatabaseSession session,
    List<HelpRequest> rows, {
    _is.ColumnSelections<HelpRequestTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HelpRequest>(
      rows,
      columns: columns?.call(HelpRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HelpRequest]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HelpRequest> updateRow(
    _is.DatabaseSession session,
    HelpRequest row, {
    _is.ColumnSelections<HelpRequestTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<HelpRequest>(
      row,
      columns: columns?.call(HelpRequest.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HelpRequest] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HelpRequest?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<HelpRequestUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<HelpRequest>(
      id,
      columnValues: columnValues(HelpRequest.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HelpRequest]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HelpRequest>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HelpRequestUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<HelpRequestTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HelpRequest>(
      columnValues: columnValues(HelpRequest.t.updateTable),
      where: where(HelpRequest.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HelpRequest]s in the list and returns the deleted rows.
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
  Future<List<HelpRequest>> delete(
    _is.DatabaseSession session,
    List<HelpRequest> rows, {
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HelpRequest>(
      rows,
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HelpRequest].
  Future<HelpRequest> deleteRow(
    _is.DatabaseSession session,
    HelpRequest row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HelpRequest>(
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
  Future<List<HelpRequest>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HelpRequestTable> where,
    _is.OrderByBuilder<HelpRequestTable>? orderBy,
    _is.OrderByListBuilder<HelpRequestTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HelpRequest>(
      where: where(HelpRequest.t),
      orderBy: orderBy?.call(HelpRequest.t),
      orderByList: orderByList?.call(HelpRequest.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HelpRequestTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HelpRequest>(
      where: where?.call(HelpRequest.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HelpRequest] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HelpRequestTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HelpRequest>(
      where: where(HelpRequest.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
