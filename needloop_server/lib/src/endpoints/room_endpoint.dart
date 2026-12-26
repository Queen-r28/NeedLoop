import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/room_auth.dart';

/// Manages room creation, anonymous joining, lifecycle start, and live sync.
class RoomEndpoint extends Endpoint {
  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const _codeLength = 6;
  static const _maxTitleLength = 80;
  static const _maxNicknameLength = 32;
  static const _maxCodeAttempts = 8;

  static final Random _secureRandom = Random.secure();

  @override
  bool get requireLogin => true;

  /// Creates a new room in [RoomStatus.waiting] and registers the caller as host.
  Future<JoinResult> createRoom(
    Session session, {
    required String title,
    required String nickname,
  }) async {
    final cleanTitle = RoomAuth.validateRequiredText(
      title,
      field: 'Room name',
      maxLength: _maxTitleLength,
    );
    final cleanNickname = RoomAuth.validateRequiredText(
      nickname,
      field: 'Nickname',
      maxLength: _maxNicknameLength,
    );

    final hostToken = _generateToken();
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((tx) async {
      Room? createdRoom;
      for (var attempt = 0; attempt < _maxCodeAttempts; attempt++) {
        final candidateCode = _generateCode();
        final existing = await Room.db.findFirstRow(
          session,
          where: (t) => t.code.equals(candidateCode),
          transaction: tx,
        );
        if (existing != null) continue;

        createdRoom = await Room.db.insertRow(
          session,
          Room(
            code: candidateCode,
            title: cleanTitle,
            status: RoomStatus.waiting,
            hostToken: hostToken,
            createdAt: now,
          ),
          transaction: tx,
        );
        break;
      }

      if (createdRoom == null || createdRoom.id == null) {
        throw NeedloopException(
          message: 'Could not allocate a unique room code. Please try again.',
          code: 'code_allocation_failed',
        );
      }

      final hostParticipant = await Participant.db.insertRow(
        session,
        Participant(
          roomId: createdRoom.id!,
          nickname: cleanNickname,
          token: hostToken,
          isHost: true,
          joinedAt: now,
        ),
        transaction: tx,
      );

      return JoinResult(
        room: createdRoom.copyWith(hostToken: null),
        participant: hostParticipant.copyWith(token: null),
        sessionToken: hostToken,
      );
    });

    return result;
  }

  /// Joins an existing non-ended room using its 6-character [code] and an anonymous [nickname].
  Future<JoinResult> joinRoom(
    Session session, {
    required String code,
    required String nickname,
  }) async {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.length != _codeLength ||
        !RegExp(r'^[A-Z0-9]{6}$').hasMatch(cleanCode)) {
      throw NeedloopException(
        message: 'Enter a valid 6-character room code.',
        code: 'invalid_code',
      );
    }

    final cleanNickname = RoomAuth.validateRequiredText(
      nickname,
      field: 'Nickname',
      maxLength: _maxNicknameLength,
    );

    final result = await session.db.transaction<JoinResult>((tx) async {
      final room = await Room.db.findFirstRow(
        session,
        where: (t) => t.code.equals(cleanCode),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (room == null || room.id == null) {
        throw NeedloopException(
          message: 'No room found with code $cleanCode.',
          code: 'room_not_found',
        );
      }
      if (room.status == RoomStatus.ended) {
        throw NeedloopException(
          message: 'This room has already ended.',
          code: 'room_ended',
        );
      }

      final participantToken = _generateToken();
      final participant = await Participant.db.insertRow(
        session,
        Participant(
          roomId: room.id!,
          nickname: cleanNickname,
          token: participantToken,
          isHost: false,
          joinedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      return JoinResult(
        room: room.copyWith(hostToken: null),
        participant: participant.copyWith(token: null),
        sessionToken: participantToken,
      );
    });

    await session.messages.postMessage(
      RoomAuth.roomChannel(result.room.id!),
      RoomEvent(
        type: RoomEventType.participantJoined,
        room: result.room,
        participant: result.participant,
      ),
    );

    return result;
  }

  /// Host-only action transitioning a room from [RoomStatus.waiting] to [RoomStatus.live].
  Future<Room> startRoom(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async {
    final (updatedRoom, didTransition) = await session.db
        .transaction<(Room, bool)>((tx) async {
          final room = await RoomAuth.requireHost(
            session,
            roomId,
            sessionToken,
            transaction: tx,
            lockMode: LockMode.forUpdate,
          );

          if (room.status == RoomStatus.ended) {
            throw NeedloopException(
              message: 'Cannot start a room that has already ended.',
              code: 'room_ended',
            );
          }
          if (room.status == RoomStatus.live) {
            return (room, false);
          }

          final updated = await Room.db.updateRow(
            session,
            room.copyWith(
              status: RoomStatus.live,
              startedAt: DateTime.now().toUtc(),
            ),
            transaction: tx,
          );
          return (updated, true);
        });

    if (didTransition) {
      await session.messages.postMessage(
        RoomAuth.roomChannel(roomId),
        RoomEvent(
          type: RoomEventType.roomUpdated,
          room: updatedRoom,
        ),
      );
    }

    return updatedRoom;
  }

  /// Host-only action ending a room and broadcasting the final summary live.
  ///
  /// Marks the room as [RoomStatus.ended] in PostgreSQL (blocking new joins,
  /// posts, and claims) and emits [RoomEventType.roomEnded] with session stats
  /// so every connected device switches immediately to the Session Ended view.
  Future<RoomSummary> endRoom(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async {
    final result = await session.db.transaction<(RoomSummary, bool)>((
      tx,
    ) async {
      final room = await RoomAuth.requireHost(
        session,
        roomId,
        sessionToken,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );

      var finalRoom = room;
      var didTransition = false;
      if (room.status != RoomStatus.ended) {
        finalRoom = await Room.db.updateRow(
          session,
          room.copyWith(
            status: RoomStatus.ended,
            endedAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        didTransition = true;
      }

      final participantCount = await Participant.db.count(
        session,
        where: (t) => t.roomId.equals(roomId),
        transaction: tx,
      );
      final requests = await HelpRequest.db.find(
        session,
        where: (t) => t.roomId.equals(roomId),
        transaction: tx,
      );

      final openCount = requests
          .where((r) => r.status == HelpRequestStatus.open)
          .length;
      final claimedCount = requests
          .where((r) => r.status == HelpRequestStatus.claimed)
          .length;
      final resolvedCount = requests
          .where((r) => r.status == HelpRequestStatus.resolved)
          .length;

      final summary = RoomSummary(
        room: finalRoom,
        participantCount: participantCount,
        totalRequests: requests.length,
        openRequests: openCount,
        claimedRequests: claimedCount,
        resolvedRequests: resolvedCount,
      );

      return (summary, didTransition);
    });

    final (summary, didTransition) = result;
    if (didTransition) {
      await session.messages.postMessage(
        RoomAuth.roomChannel(roomId),
        RoomEvent(
          type: RoomEventType.roomEnded,
          room: summary.room,
          summary: summary,
        ),
      );
    }

    return summary;
  }

  /// Host-only cleanup deleting an already-ended room from PostgreSQL.
  ///
  /// Foreign keys on `participant` and `help_request` use `ON DELETE CASCADE`,
  /// so deleting the room removes all temporary session rows atomically.
  Future<bool> deleteEndedRoom(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async {
    return session.db.transaction<bool>((tx) async {
      final room = await RoomAuth.requireHost(
        session,
        roomId,
        sessionToken,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (room.status != RoomStatus.ended) {
        throw NeedloopException(
          message: 'End the room before clearing its data.',
          code: 'room_not_ended',
        );
      }

      await Room.db.deleteRow(session, room, transaction: tx);
      return true;
    });
  }

  /// Subscribes an authorized participant to a room's real-time updates.
  ///
  /// Yields an initial [RoomEventType.snapshot] event loaded from PostgreSQL so
  /// late joiners and reconnects immediately see the full current room state.
  Stream<RoomEvent> watchRoom(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async* {
    await RoomAuth.requireParticipant(session, roomId, sessionToken);

    // Subscribe before querying PostgreSQL so events emitted during the read
    // are buffered instead of dropped.
    final updateStream = session.messages.createStream<RoomEvent>(
      RoomAuth.roomChannel(roomId),
    );

    final room = await Room.db.findById(session, roomId);
    if (room == null) {
      throw NeedloopException(
        message: 'This room no longer exists.',
        code: 'room_not_found',
      );
    }

    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.joinedAt.asc(), t.id.asc()],
    );

    final helpRequests = await HelpRequest.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );

    yield RoomEvent(
      type: RoomEventType.snapshot,
      room: room,
      snapshot: RoomSnapshot(
        room: room,
        participants: participants,
        helpRequests: helpRequests,
      ),
    );

    await for (final event in updateStream) {
      yield event;
    }
  }

  String _generateCode() {
    final buffer = StringBuffer();
    for (var i = 0; i < _codeLength; i++) {
      buffer.write(_codeAlphabet[_secureRandom.nextInt(_codeAlphabet.length)]);
    }
    return buffer.toString();
  }

  String _generateToken() {
    final bytes = List<int>.generate(24, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
