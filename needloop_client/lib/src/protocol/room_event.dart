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
import 'room_event_type.dart' as _ixznicrg;
import 'room_snapshot.dart' as _idho5v64;
import 'room_summary.dart' as _ia6v0hy3;

/// Real-time message streamed to all participants watching a room.
abstract class RoomEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomEvent._({
    required this.type,
    this.room,
    this.participant,
    this.helpRequest,
    this.snapshot,
    this.summary,
  });

  factory RoomEvent({
    required _ixznicrg.RoomEventType type,
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    _izljmke6.HelpRequest? helpRequest,
    _idho5v64.RoomSnapshot? snapshot,
    _ia6v0hy3.RoomSummary? summary,
  }) = _RoomEventImpl;

  factory RoomEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomEvent(
      type: _ixznicrg.RoomEventType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      room: jsonSerialization['room'] == null
          ? null
          : _iorabu9j.Protocol().deserialize<_ieflxecy.Room>(
              jsonSerialization['room'],
            ),
      participant: jsonSerialization['participant'] == null
          ? null
          : _iorabu9j.Protocol().deserialize<_ih83ei55.Participant>(
              jsonSerialization['participant'],
            ),
      helpRequest: jsonSerialization['helpRequest'] == null
          ? null
          : _iorabu9j.Protocol().deserialize<_izljmke6.HelpRequest>(
              jsonSerialization['helpRequest'],
            ),
      snapshot: jsonSerialization['snapshot'] == null
          ? null
          : _iorabu9j.Protocol().deserialize<_idho5v64.RoomSnapshot>(
              jsonSerialization['snapshot'],
            ),
      summary: jsonSerialization['summary'] == null
          ? null
          : _iorabu9j.Protocol().deserialize<_ia6v0hy3.RoomSummary>(
              jsonSerialization['summary'],
            ),
    );
  }

  /// Event kind determining which payload fields are populated.
  _ixznicrg.RoomEventType type;

  /// Updated room state when applicable.
  _ieflxecy.Room? room;

  /// Added or removed participant when applicable.
  _ih83ei55.Participant? participant;

  /// Newly created or updated help request when applicable.
  _izljmke6.HelpRequest? helpRequest;

  /// Initial full room snapshot sent when subscribing to watchRoom.
  _idho5v64.RoomSnapshot? snapshot;

  /// Final session summary included with `roomEnded` events.
  _ia6v0hy3.RoomSummary? summary;

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomEvent copyWith({
    _ixznicrg.RoomEventType? type,
    _ieflxecy.Room? room = const _UndefinedRoomEvent$room(),
    _ih83ei55.Participant? participant =
        const _UndefinedRoomEvent$participant(),
    _izljmke6.HelpRequest? helpRequest =
        const _UndefinedRoomEvent$helpRequest(),
    _idho5v64.RoomSnapshot? snapshot = const _UndefinedRoomEvent$snapshot(),
    _ia6v0hy3.RoomSummary? summary = const _UndefinedRoomEvent$summary(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomEvent',
      'type': type.toJson(),
      if (room != null) 'room': room?.toJson(),
      if (participant != null) 'participant': participant?.toJson(),
      if (helpRequest != null) 'helpRequest': helpRequest?.toJson(),
      if (snapshot != null) 'snapshot': snapshot?.toJson(),
      if (summary != null) 'summary': summary?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomEvent',
      'type': type.toJson(),
      if (room != null) 'room': room?.toJsonForProtocol(),
      if (participant != null) 'participant': participant?.toJsonForProtocol(),
      if (helpRequest != null) 'helpRequest': helpRequest?.toJsonForProtocol(),
      if (snapshot != null) 'snapshot': snapshot?.toJsonForProtocol(),
      if (summary != null) 'summary': summary?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedRoomEvent$room extends _isc.UndefinedSentinel
    implements _ieflxecy.Room {
  const _UndefinedRoomEvent$room();
}

class _UndefinedRoomEvent$participant extends _isc.UndefinedSentinel
    implements _ih83ei55.Participant {
  const _UndefinedRoomEvent$participant();
}

class _UndefinedRoomEvent$helpRequest extends _isc.UndefinedSentinel
    implements _izljmke6.HelpRequest {
  const _UndefinedRoomEvent$helpRequest();
}

class _UndefinedRoomEvent$snapshot extends _isc.UndefinedSentinel
    implements _idho5v64.RoomSnapshot {
  const _UndefinedRoomEvent$snapshot();
}

class _UndefinedRoomEvent$summary extends _isc.UndefinedSentinel
    implements _ia6v0hy3.RoomSummary {
  const _UndefinedRoomEvent$summary();
}

class _RoomEventImpl extends RoomEvent {
  _RoomEventImpl({
    required _ixznicrg.RoomEventType type,
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    _izljmke6.HelpRequest? helpRequest,
    _idho5v64.RoomSnapshot? snapshot,
    _ia6v0hy3.RoomSummary? summary,
  }) : super._(
         type: type,
         room: room,
         participant: participant,
         helpRequest: helpRequest,
         snapshot: snapshot,
         summary: summary,
       );

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomEvent copyWith({
    _ixznicrg.RoomEventType? type,
    _ieflxecy.Room? room = const _UndefinedRoomEvent$room(),
    _ih83ei55.Participant? participant =
        const _UndefinedRoomEvent$participant(),
    _izljmke6.HelpRequest? helpRequest =
        const _UndefinedRoomEvent$helpRequest(),
    _idho5v64.RoomSnapshot? snapshot = const _UndefinedRoomEvent$snapshot(),
    _ia6v0hy3.RoomSummary? summary = const _UndefinedRoomEvent$summary(),
  }) {
    return RoomEvent(
      type: type ?? this.type,
      room: room is _isc.UndefinedSentinel ? this.room?.copyWith() : room,
      participant: participant is _isc.UndefinedSentinel
          ? this.participant?.copyWith()
          : participant,
      helpRequest: helpRequest is _isc.UndefinedSentinel
          ? this.helpRequest?.copyWith()
          : helpRequest,
      snapshot: snapshot is _isc.UndefinedSentinel
          ? this.snapshot?.copyWith()
          : snapshot,
      summary: summary is _isc.UndefinedSentinel
          ? this.summary?.copyWith()
          : summary,
    );
  }
}
