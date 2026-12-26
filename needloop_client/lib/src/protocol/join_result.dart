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
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;

/// Returned once when a user creates or joins a room.
abstract class JoinResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JoinResult._({
    required this.room,
    required this.participant,
    required this.sessionToken,
  });

  factory JoinResult({
    required _ieflxecy.Room room,
    required _ih83ei55.Participant participant,
    required String sessionToken,
  }) = _JoinResultImpl;

  factory JoinResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return JoinResult(
      room: _iorabu9j.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participant: _iorabu9j.Protocol().deserialize<_ih83ei55.Participant>(
        jsonSerialization['participant'],
      ),
      sessionToken: jsonSerialization['sessionToken'] as String,
    );
  }

  /// The created or joined room.
  _ieflxecy.Room room;

  /// The caller's participant record (token omitted by serverOnly scope).
  _ih83ei55.Participant participant;

  /// Opaque caller-specific session token used for subsequent authorized calls.
  String sessionToken;

  /// Returns a shallow copy of this [JoinResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JoinResult copyWith({
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    String? sessionToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JoinResult',
      'room': room.toJson(),
      'participant': participant.toJson(),
      'sessionToken': sessionToken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JoinResult',
      'room': room.toJsonForProtocol(),
      'participant': participant.toJsonForProtocol(),
      'sessionToken': sessionToken,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _JoinResultImpl extends JoinResult {
  _JoinResultImpl({
    required _ieflxecy.Room room,
    required _ih83ei55.Participant participant,
    required String sessionToken,
  }) : super._(
         room: room,
         participant: participant,
         sessionToken: sessionToken,
       );

  /// Returns a shallow copy of this [JoinResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JoinResult copyWith({
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    String? sessionToken,
  }) {
    return JoinResult(
      room: room ?? this.room.copyWith(),
      participant: participant ?? this.participant.copyWith(),
      sessionToken: sessionToken ?? this.sessionToken,
    );
  }
}
