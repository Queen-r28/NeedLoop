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

/// Event types emitted over the room real-time stream.
enum RoomEventType implements _isc.SerializableModel {
  snapshot,
  roomUpdated,
  participantJoined,
  participantLeft,
  helpRequestCreated,
  helpRequestUpdated,
  roomEnded;

  static RoomEventType fromJson(String name) {
    switch (name) {
      case 'snapshot':
        return RoomEventType.snapshot;
      case 'roomUpdated':
        return RoomEventType.roomUpdated;
      case 'participantJoined':
        return RoomEventType.participantJoined;
      case 'participantLeft':
        return RoomEventType.participantLeft;
      case 'helpRequestCreated':
        return RoomEventType.helpRequestCreated;
      case 'helpRequestUpdated':
        return RoomEventType.helpRequestUpdated;
      case 'roomEnded':
        return RoomEventType.roomEnded;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "RoomEventType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
