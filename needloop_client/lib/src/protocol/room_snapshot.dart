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
import 'help_request.dart' as _izljmke6;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;

/// Full current room state persisted in PostgreSQL, delivered on stream subscribe.
abstract class RoomSnapshot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomSnapshot._({
    required this.room,
    required this.participants,
    required this.helpRequests,
  });

  factory RoomSnapshot({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    required List<_izljmke6.HelpRequest> helpRequests,
  }) = _RoomSnapshotImpl;

  factory RoomSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomSnapshot(
      room: _iorabu9j.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participants: _iorabu9j.Protocol()
          .deserialize<List<_ih83ei55.Participant>>(
            jsonSerialization['participants'],
          ),
      helpRequests: _iorabu9j.Protocol()
          .deserialize<List<_izljmke6.HelpRequest>>(
            jsonSerialization['helpRequests'],
          ),
    );
  }

  /// Latest room record.
  _ieflxecy.Room room;

  /// Current participants ordered by join time.
  List<_ih83ei55.Participant> participants;

  /// Current help requests persisted for the room.
  List<_izljmke6.HelpRequest> helpRequests;

  /// Returns a shallow copy of this [RoomSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomSnapshot copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    List<_izljmke6.HelpRequest>? helpRequests,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomSnapshot',
      'room': room.toJson(),
      'participants': participants.toJson(valueToJson: (v) => v.toJson()),
      'helpRequests': helpRequests.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomSnapshot',
      'room': room.toJsonForProtocol(),
      'participants': participants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'helpRequests': helpRequests.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomSnapshotImpl extends RoomSnapshot {
  _RoomSnapshotImpl({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    required List<_izljmke6.HelpRequest> helpRequests,
  }) : super._(
         room: room,
         participants: participants,
         helpRequests: helpRequests,
       );

  /// Returns a shallow copy of this [RoomSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomSnapshot copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    List<_izljmke6.HelpRequest>? helpRequests,
  }) {
    return RoomSnapshot(
      room: room ?? this.room.copyWith(),
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
      helpRequests:
          helpRequests ?? this.helpRequests.map((e0) => e0.copyWith()).toList(),
    );
  }
}
