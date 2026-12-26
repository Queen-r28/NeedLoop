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

/// Immutable charge entry automatically appended to a friend's account when an
/// item costing above ₹5 is not returned.
///
/// `amountRupees` always equals the exact `costRupees` entered by the owner.
abstract class UserAccountCharge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? debtorUserId,
    String? debtorEmail,
    required String debtorName,
    required _isc.UuidValue ownerUserId,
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
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['debtorUserId'],
            ),
      debtorEmail: jsonSerialization['debtorEmail'] as String?,
      debtorName: jsonSerialization['debtorName'] as String,
      ownerUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['ownerUserId'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      itemName: jsonSerialization['itemName'] as String,
      amountRupees: (jsonSerialization['amountRupees'] as num).toDouble(),
      reason: jsonSerialization['reason'] as String,
      isSettled: jsonSerialization['isSettled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isSettled']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      settledAt: jsonSerialization['settledAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['settledAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Linked borrow record (unique so an item can never be double-charged).
  int borrowItemId;

  /// Friend's authenticated user ID if matched.
  _isc.UuidValue? debtorUserId;

  /// Friend's lowercase email for automatic linking on sign-in.
  String? debtorEmail;

  /// Friend's display name snapshot.
  String debtorName;

  /// Product owner's authenticated user ID.
  _isc.UuidValue ownerUserId;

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

  /// Returns a shallow copy of this [UserAccountCharge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserAccountCharge copyWith({
    int? id,
    int? borrowItemId,
    _isc.UuidValue? debtorUserId = const _isc.$UndefinedUuidValue(),
    String? debtorEmail,
    String? debtorName,
    _isc.UuidValue? ownerUserId,
    String? ownerName,
    String? itemName,
    double? amountRupees,
    String? reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserAccountChargeImpl extends UserAccountCharge {
  _UserAccountChargeImpl({
    int? id,
    required int borrowItemId,
    _isc.UuidValue? debtorUserId,
    String? debtorEmail,
    required String debtorName,
    required _isc.UuidValue ownerUserId,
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
  @_isc.useResult
  @override
  UserAccountCharge copyWith({
    Object? id = _Undefined,
    int? borrowItemId,
    _isc.UuidValue? debtorUserId = const _isc.$UndefinedUuidValue(),
    Object? debtorEmail = _Undefined,
    String? debtorName,
    _isc.UuidValue? ownerUserId,
    String? ownerName,
    String? itemName,
    double? amountRupees,
    String? reason,
    bool? isSettled,
    DateTime? createdAt,
    DateTime? settledAt = const _isc.$UndefinedDateTime(),
  }) {
    return UserAccountCharge(
      id: id is int? ? id : this.id,
      borrowItemId: borrowItemId ?? this.borrowItemId,
      debtorUserId: debtorUserId is _isc.UndefinedSentinel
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
      settledAt: settledAt is _isc.UndefinedSentinel
          ? this.settledAt
          : settledAt,
    );
  }
}
