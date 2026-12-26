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
import 'package:needloop_client/src/protocol/protocol.dart' as _iorabu9j;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'user_account_charge.dart' as _itc05gxg;

/// Aggregated account balance and charge history for the signed-in user.
abstract class AccountSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AccountSummary._({
    required this.totalDueToPayRupees,
    required this.totalOwedToMeRupees,
    required this.pendingReturnCount,
    required this.charges,
  });

  factory AccountSummary({
    required double totalDueToPayRupees,
    required double totalOwedToMeRupees,
    required int pendingReturnCount,
    required List<_itc05gxg.UserAccountCharge> charges,
  }) = _AccountSummaryImpl;

  factory AccountSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccountSummary(
      totalDueToPayRupees: (jsonSerialization['totalDueToPayRupees'] as num)
          .toDouble(),
      totalOwedToMeRupees: (jsonSerialization['totalOwedToMeRupees'] as num)
          .toDouble(),
      pendingReturnCount: jsonSerialization['pendingReturnCount'] as int,
      charges: _iorabu9j.Protocol()
          .deserialize<List<_itc05gxg.UserAccountCharge>>(
            jsonSerialization['charges'],
          ),
    );
  }

  /// Total unsettled INR charges on the caller's own account (owed to friends).
  double totalDueToPayRupees;

  /// Total unsettled INR charges owed to the caller by friends.
  double totalOwedToMeRupees;

  /// Count of active unreturned items above ₹5 not yet charged.
  int pendingReturnCount;

  /// Itemized charge ledger entries involving the caller.
  List<_itc05gxg.UserAccountCharge> charges;

  /// Returns a shallow copy of this [AccountSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AccountSummary copyWith({
    double? totalDueToPayRupees,
    double? totalOwedToMeRupees,
    int? pendingReturnCount,
    List<_itc05gxg.UserAccountCharge>? charges,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccountSummary',
      'totalDueToPayRupees': totalDueToPayRupees,
      'totalOwedToMeRupees': totalOwedToMeRupees,
      'pendingReturnCount': pendingReturnCount,
      'charges': charges.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccountSummary',
      'totalDueToPayRupees': totalDueToPayRupees,
      'totalOwedToMeRupees': totalOwedToMeRupees,
      'pendingReturnCount': pendingReturnCount,
      'charges': charges.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AccountSummaryImpl extends AccountSummary {
  _AccountSummaryImpl({
    required double totalDueToPayRupees,
    required double totalOwedToMeRupees,
    required int pendingReturnCount,
    required List<_itc05gxg.UserAccountCharge> charges,
  }) : super._(
         totalDueToPayRupees: totalDueToPayRupees,
         totalOwedToMeRupees: totalOwedToMeRupees,
         pendingReturnCount: pendingReturnCount,
         charges: charges,
       );

  /// Returns a shallow copy of this [AccountSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AccountSummary copyWith({
    double? totalDueToPayRupees,
    double? totalOwedToMeRupees,
    int? pendingReturnCount,
    List<_itc05gxg.UserAccountCharge>? charges,
  }) {
    return AccountSummary(
      totalDueToPayRupees: totalDueToPayRupees ?? this.totalDueToPayRupees,
      totalOwedToMeRupees: totalOwedToMeRupees ?? this.totalOwedToMeRupees,
      pendingReturnCount: pendingReturnCount ?? this.pendingReturnCount,
      charges: charges ?? this.charges.map((e0) => e0.copyWith()).toList(),
    );
  }
}
