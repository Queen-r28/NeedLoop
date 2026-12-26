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
import 'room_status.dart' as _ilj1at52;

/// A shared physical-space room where participants coordinate immediate needs.
abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Room._({
    this.id,
    required this.code,
    required this.title,
    _ilj1at52.RoomStatus? status,
    DateTime? createdAt,
    this.startedAt,
    this.endedAt,
  }) : status = status ?? _ilj1at52.RoomStatus.waiting,
       createdAt = createdAt ?? DateTime.now();

  factory Room({
    int? id,
    required String code,
    required String title,
    _ilj1at52.RoomStatus? status,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      status: jsonSerialization['status'] == null
          ? null
          : _ilj1at52.RoomStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Unique 6-character join code (uppercase, unambiguous alphabet).
  String code;

  /// Human-readable name for the room, event, or session.
  String title;

  /// Current lifecycle state: waiting, live, or ended.
  _ilj1at52.RoomStatus status;

  /// UTC timestamp when the room was created.
  DateTime createdAt;

  /// UTC timestamp when the host transitioned the room to live.
  DateTime? startedAt;

  /// UTC timestamp when the host ended the room.
  DateTime? endedAt;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Room copyWith({
    int? id,
    String? code,
    String? title,
    _ilj1at52.RoomStatus? status,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      'title': title,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String code,
    required String title,
    _ilj1at52.RoomStatus? status,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) : super._(
         id: id,
         code: code,
         title: title,
         status: status,
         createdAt: createdAt,
         startedAt: startedAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? code,
    String? title,
    _ilj1at52.RoomStatus? status,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Room(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
    );
  }
}
