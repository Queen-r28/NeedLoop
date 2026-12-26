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
import 'room.dart' as _ieflxecy;

/// Snapshot summary delivered when a host ends a room.
abstract class RoomSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomSummary._({
    required this.room,
    required this.participantCount,
    required this.totalRequests,
    required this.openRequests,
    required this.claimedRequests,
    required this.resolvedRequests,
  });

  factory RoomSummary({
    required _ieflxecy.Room room,
    required int participantCount,
    required int totalRequests,
    required int openRequests,
    required int claimedRequests,
    required int resolvedRequests,
  }) = _RoomSummaryImpl;

  factory RoomSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomSummary(
      room: _iorabu9j.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participantCount: jsonSerialization['participantCount'] as int,
      totalRequests: jsonSerialization['totalRequests'] as int,
      openRequests: jsonSerialization['openRequests'] as int,
      claimedRequests: jsonSerialization['claimedRequests'] as int,
      resolvedRequests: jsonSerialization['resolvedRequests'] as int,
    );
  }

  /// Final room state (`status == ended`, `endedAt` populated).
  _ieflxecy.Room room;

  /// Total participants who joined the room.
  int participantCount;

  /// Total help requests posted during the session.
  int totalRequests;

  /// Requests left in `open` state when the room ended.
  int openRequests;

  /// Requests left in `claimed` state when the room ended.
  int claimedRequests;

  /// Requests completed (`resolved`) during the session.
  int resolvedRequests;

  /// Returns a shallow copy of this [RoomSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomSummary copyWith({
    _ieflxecy.Room? room,
    int? participantCount,
    int? totalRequests,
    int? openRequests,
    int? claimedRequests,
    int? resolvedRequests,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomSummary',
      'room': room.toJson(),
      'participantCount': participantCount,
      'totalRequests': totalRequests,
      'openRequests': openRequests,
      'claimedRequests': claimedRequests,
      'resolvedRequests': resolvedRequests,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomSummary',
      'room': room.toJsonForProtocol(),
      'participantCount': participantCount,
      'totalRequests': totalRequests,
      'openRequests': openRequests,
      'claimedRequests': claimedRequests,
      'resolvedRequests': resolvedRequests,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomSummaryImpl extends RoomSummary {
  _RoomSummaryImpl({
    required _ieflxecy.Room room,
    required int participantCount,
    required int totalRequests,
    required int openRequests,
    required int claimedRequests,
    required int resolvedRequests,
  }) : super._(
         room: room,
         participantCount: participantCount,
         totalRequests: totalRequests,
         openRequests: openRequests,
         claimedRequests: claimedRequests,
         resolvedRequests: resolvedRequests,
       );

  /// Returns a shallow copy of this [RoomSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomSummary copyWith({
    _ieflxecy.Room? room,
    int? participantCount,
    int? totalRequests,
    int? openRequests,
    int? claimedRequests,
    int? resolvedRequests,
  }) {
    return RoomSummary(
      room: room ?? this.room.copyWith(),
      participantCount: participantCount ?? this.participantCount,
      totalRequests: totalRequests ?? this.totalRequests,
      openRequests: openRequests ?? this.openRequests,
      claimedRequests: claimedRequests ?? this.claimedRequests,
      resolvedRequests: resolvedRequests ?? this.resolvedRequests,
    );
  }
}
