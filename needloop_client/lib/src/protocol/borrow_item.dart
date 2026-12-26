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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'borrow_status.dart' as _i02oesee;

/// Persistent record of an item lent between users with cost-based return tracking.
///
/// Items costing strictly more than 5 rupees (`costRupees > 5`) require return.
abstract class BorrowItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    required _isc.UuidValue ownerUserId,
    required String ownerName,
    required String borrowerName,
    _isc.UuidValue? borrowerUserId,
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
      ownerUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['ownerUserId'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      borrowerName: jsonSerialization['borrowerName'] as String,
      borrowerUserId: jsonSerialization['borrowerUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['borrowerUserId'],
            ),
      borrowerEmail: jsonSerialization['borrowerEmail'] as String?,
      itemName: jsonSerialization['itemName'] as String,
      costRupees: (jsonSerialization['costRupees'] as num).toDouble(),
      requiresReturn: _isc.BoolJsonExtension.fromJson(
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
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['borrowedAt'],
            ),
      returnedAt: jsonSerialization['returnedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['returnedAt'],
            ),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Authenticated user ID of the product owner.
  _isc.UuidValue ownerUserId;

  /// Display name snapshot of the owner.
  String ownerName;

  /// Friend's display name who borrowed the item.
  String borrowerName;

  /// Optional authenticated user ID of the friend, matched by email when known.
  _isc.UuidValue? borrowerUserId;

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

  /// Returns a shallow copy of this [BorrowItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BorrowItem copyWith({
    int? id,
    _isc.UuidValue? ownerUserId,
    String? ownerName,
    String? borrowerName,
    _isc.UuidValue? borrowerUserId = const _isc.$UndefinedUuidValue(),
    String? borrowerEmail,
    String? itemName,
    double? costRupees,
    bool? requiresReturn,
    _i02oesee.BorrowStatus? status,
    String? notes,
    int? roomId,
    DateTime? borrowedAt,
    DateTime? returnedAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BorrowItemImpl extends BorrowItem {
  _BorrowItemImpl({
    int? id,
    required _isc.UuidValue ownerUserId,
    required String ownerName,
    required String borrowerName,
    _isc.UuidValue? borrowerUserId,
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
  @_isc.useResult
  @override
  BorrowItem copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? ownerUserId,
    String? ownerName,
    String? borrowerName,
    _isc.UuidValue? borrowerUserId = const _isc.$UndefinedUuidValue(),
    Object? borrowerEmail = _Undefined,
    String? itemName,
    double? costRupees,
    bool? requiresReturn,
    _i02oesee.BorrowStatus? status,
    Object? notes = _Undefined,
    Object? roomId = _Undefined,
    DateTime? borrowedAt,
    DateTime? returnedAt = const _isc.$UndefinedDateTime(),
    DateTime? updatedAt,
  }) {
    return BorrowItem(
      id: id is int? ? id : this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      ownerName: ownerName ?? this.ownerName,
      borrowerName: borrowerName ?? this.borrowerName,
      borrowerUserId: borrowerUserId is _isc.UndefinedSentinel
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
      returnedAt: returnedAt is _isc.UndefinedSentinel
          ? this.returnedAt
          : returnedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
