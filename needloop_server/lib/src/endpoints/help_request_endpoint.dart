import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/room_auth.dart';

/// Handles posting, listing, claiming, resolving, and real-time streaming of
/// room help requests.
class HelpRequestEndpoint extends Endpoint {
  static const _maxTitleLength = 100;
  static const _maxLocationLength = 60;

  @override
  bool get requireLogin => true;

  /// Persists a new help request in PostgreSQL and broadcasts it live to the room.
  ///
  /// Only active participants of [roomId] may post, and only while the room is
  /// in [RoomStatus.live].
  Future<HelpRequest> createRequest(
    Session session, {
    required int roomId,
    required String sessionToken,
    required String title,
    String? locationHint,
    HelpRequestCategory category = HelpRequestCategory.other,
    HelpRequestUrgency urgency = HelpRequestUrgency.normal,
  }) async {
    final cleanTitle = RoomAuth.validateRequiredText(
      title,
      field: 'Help request',
      maxLength: _maxTitleLength,
    );
    final cleanLocation = RoomAuth.validateOptionalText(
      locationHint,
      field: 'Location / spot',
      maxLength: _maxLocationLength,
    );

    final (room, created) = await session.db.transaction<(Room, HelpRequest)>((
      tx,
    ) async {
      final room = await Room.db.findById(
        session,
        roomId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (room == null) {
        throw NeedloopException(
          message: 'This room no longer exists.',
          code: 'room_not_found',
        );
      }

      final participant = await RoomAuth.requireParticipant(
        session,
        roomId,
        sessionToken,
        transaction: tx,
      );

      if (room.status == RoomStatus.waiting) {
        throw NeedloopException(
          message: 'Wait until the host starts the room before posting.',
          code: 'room_not_live',
        );
      }
      if (room.status == RoomStatus.ended) {
        throw NeedloopException(
          message: 'This room has already ended.',
          code: 'room_ended',
        );
      }

      final now = DateTime.now().toUtc();
      final inserted = await HelpRequest.db.insertRow(
        session,
        HelpRequest(
          roomId: roomId,
          authorId: participant.id!,
          authorName: participant.nickname,
          title: cleanTitle,
          locationHint: cleanLocation,
          category: category,
          urgency: urgency,
          status: HelpRequestStatus.open,
          createdAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );

      return (room, inserted);
    });

    // Broadcast on both the dedicated requests stream and the unified room stream.
    await _broadcastRequest(
      session,
      room: room,
      request: created,
      eventType: RoomEventType.helpRequestCreated,
    );

    return created;
  }

  /// Atomically claims an [HelpRequestStatus.open] request for the caller.
  ///
  /// Uses a row-level lock (`FOR UPDATE`) inside a transaction to prevent two
  /// participants from double-claiming the same request simultaneously.
  Future<HelpRequest> claimRequest(
    Session session, {
    required int requestId,
    required String sessionToken,
  }) async {
    final result = await session.db.transaction<(Room, HelpRequest)>((
      tx,
    ) async {
      final request = await HelpRequest.db.findById(
        session,
        requestId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (request == null || request.id == null) {
        throw NeedloopException(
          message: 'This help request no longer exists.',
          code: 'request_not_found',
        );
      }

      final room = await Room.db.findById(
        session,
        request.roomId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (room == null) {
        throw NeedloopException(
          message: 'This room no longer exists.',
          code: 'room_not_found',
        );
      }

      final participant = await RoomAuth.requireParticipant(
        session,
        request.roomId,
        sessionToken,
        transaction: tx,
      );

      if (room.status != RoomStatus.live) {
        throw NeedloopException(
          message: room.status == RoomStatus.ended
              ? 'This room has already ended.'
              : 'Wait until the host starts the room before claiming.',
          code: room.status == RoomStatus.ended
              ? 'room_ended'
              : 'room_not_live',
        );
      }

      if (request.status == HelpRequestStatus.claimed) {
        final byName = request.claimedByNickname ?? 'someone else';
        throw NeedloopException(
          message: 'Already claimed by $byName.',
          code: 'already_claimed',
        );
      }
      if (request.status == HelpRequestStatus.resolved) {
        throw NeedloopException(
          message: 'This request has already been resolved.',
          code: 'already_resolved',
        );
      }

      if (request.authorId == participant.id) {
        throw NeedloopException(
          message:
              "You can't claim your own request — mark it resolved instead.",
          code: 'cannot_claim_own',
        );
      }

      final now = DateTime.now().toUtc();
      final updated = await HelpRequest.db.updateRow(
        session,
        request.copyWith(
          status: HelpRequestStatus.claimed,
          claimedByParticipantId: participant.id,
          claimedByNickname: participant.nickname,
          claimedAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );

      return (room, updated);
    });

    final (room, updated) = result;
    await _broadcastRequest(
      session,
      room: room,
      request: updated,
      eventType: RoomEventType.helpRequestUpdated,
    );

    return updated;
  }

  /// Resolves a help request if the caller is the requester, claimer, or host.
  ///
  /// Uses a row-level lock inside a transaction so concurrent resolves stay
  /// consistent and idempotent.
  Future<HelpRequest> resolveRequest(
    Session session, {
    required int requestId,
    required String sessionToken,
  }) async {
    final result = await session.db.transaction<(Room, HelpRequest, bool)>((
      tx,
    ) async {
      final request = await HelpRequest.db.findById(
        session,
        requestId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (request == null || request.id == null) {
        throw NeedloopException(
          message: 'This help request no longer exists.',
          code: 'request_not_found',
        );
      }

      final room = await Room.db.findById(
        session,
        request.roomId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (room == null) {
        throw NeedloopException(
          message: 'This room no longer exists.',
          code: 'room_not_found',
        );
      }

      final participant = await RoomAuth.requireParticipant(
        session,
        request.roomId,
        sessionToken,
        transaction: tx,
      );

      if (room.status == RoomStatus.ended) {
        throw NeedloopException(
          message: 'This room has already ended.',
          code: 'room_ended',
        );
      }

      final trimmedToken = sessionToken.trim();
      final isAuthor = participant.id == request.authorId;
      final isClaimer =
          request.claimedByParticipantId != null &&
          participant.id == request.claimedByParticipantId;
      final hostToken = room.hostToken;
      final isHost =
          participant.isHost &&
          hostToken != null &&
          RoomAuth.constantTimeEquals(hostToken, trimmedToken);

      if (!isAuthor && !isClaimer && !isHost) {
        throw NeedloopException(
          message:
              'Only the requester, claimer, or room host can resolve this.',
          code: 'forbidden',
        );
      }

      if (request.status == HelpRequestStatus.resolved) {
        return (room, request, false);
      }

      final now = DateTime.now().toUtc();
      final updated = await HelpRequest.db.updateRow(
        session,
        request.copyWith(
          status: HelpRequestStatus.resolved,
          resolvedAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );

      return (room, updated, true);
    });

    final (room, updated, didChange) = result;
    if (didChange) {
      await _broadcastRequest(
        session,
        room: room,
        request: updated,
        eventType: RoomEventType.helpRequestUpdated,
      );
    }

    return updated;
  }

  /// Returns all persisted help requests for [roomId] (newest first).
  ///
  /// Only active participants of [roomId] may list requests.
  Future<List<HelpRequest>> listRequests(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async {
    await RoomAuth.requireParticipant(session, roomId, sessionToken);

    return HelpRequest.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  /// Streams persisted and newly created/updated help requests for [roomId].
  ///
  /// Subscribes before querying PostgreSQL so updates emitted mid-read are not
  /// missed, yields existing requests for late joiners, then forwards live events.
  Stream<HelpRequest> watchRequests(
    Session session, {
    required int roomId,
    required String sessionToken,
  }) async* {
    await RoomAuth.requireParticipant(session, roomId, sessionToken);

    final updateStream = session.messages.createStream<HelpRequest>(
      RoomAuth.helpRequestsChannel(roomId),
    );

    final existing = await HelpRequest.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
    for (final request in existing) {
      yield request;
    }

    await for (final incoming in updateStream) {
      yield incoming;
    }
  }

  Future<void> _broadcastRequest(
    Session session, {
    required Room room,
    required HelpRequest request,
    required RoomEventType eventType,
  }) async {
    await session.messages.postMessage(
      RoomAuth.helpRequestsChannel(request.roomId),
      request,
    );
    await session.messages.postMessage(
      RoomAuth.roomChannel(request.roomId),
      RoomEvent(
        type: eventType,
        room: room,
        helpRequest: request,
      ),
    );
  }
}
