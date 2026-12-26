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
import 'help_request_category.dart' as _iznyzasn;
import 'help_request_status.dart' as _i5wnq83m;
import 'help_request_urgency.dart' as _iha74dap;

/// An immediate need or help request broadcast inside a room.
abstract class HelpRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      claimedAt: jsonSerialization['claimedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['claimedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['resolvedAt'],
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

  /// Returns a shallow copy of this [HelpRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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
    DateTime? claimedAt = const _isc.$UndefinedDateTime(),
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
    DateTime? claimedAt = const _isc.$UndefinedDateTime(),
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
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
      claimedAt: claimedAt is _isc.UndefinedSentinel
          ? this.claimedAt
          : claimedAt,
      resolvedAt: resolvedAt is _isc.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
