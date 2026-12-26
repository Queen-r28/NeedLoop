import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Shared channel naming, validation, and token-based authorization helpers
/// reused across needloop endpoints.
abstract final class RoomAuth {
  static String roomChannel(int roomId) => 'needloop:room:$roomId';

  static String helpRequestsChannel(int roomId) =>
      'needloop:room:$roomId:help_requests';

  /// Verifies that [sessionToken] belongs to an active participant of [roomId].
  static Future<Participant> requireParticipant(
    Session session,
    int roomId,
    String sessionToken, {
    Transaction? transaction,
  }) async {
    final trimmedToken = sessionToken.trim();
    if (trimmedToken.isEmpty) {
      throw NeedloopException(
        message: 'Missing room session token.',
        code: 'unauthorized',
      );
    }

    final participant = await Participant.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(roomId) & t.token.equals(trimmedToken),
      transaction: transaction,
    );
    if (participant == null) {
      throw NeedloopException(
        message: 'You are not authorized for this room.',
        code: 'unauthorized',
      );
    }
    return participant;
  }

  /// Verifies that [sessionToken] belongs to the host of [roomId].
  static Future<Room> requireHost(
    Session session,
    int roomId,
    String sessionToken, {
    Transaction? transaction,
    LockMode? lockMode,
  }) async {
    final trimmedToken = sessionToken.trim();
    if (trimmedToken.isEmpty) {
      throw NeedloopException(
        message: 'Missing room session token.',
        code: 'unauthorized',
      );
    }

    final room = await Room.db.findById(
      session,
      roomId,
      lockMode: lockMode,
      transaction: transaction,
    );
    if (room == null) {
      throw NeedloopException(
        message: 'This room no longer exists.',
        code: 'room_not_found',
      );
    }

    final participant = await Participant.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(roomId) & t.token.equals(trimmedToken),
      transaction: transaction,
    );

    final hostToken = room.hostToken;
    if (participant == null) {
      throw NeedloopException(
        message: 'You are not authorized for this room.',
        code: 'unauthorized',
      );
    }
    if (hostToken == null ||
        !participant.isHost ||
        !constantTimeEquals(hostToken, trimmedToken)) {
      throw NeedloopException(
        message: 'Only the room host can perform this action.',
        code: 'forbidden',
      );
    }
    return room;
  }

  /// Trims and validates a required text field against [maxLength].
  static String validateRequiredText(
    String raw, {
    required String field,
    required int maxLength,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw NeedloopException(
        message: '$field cannot be empty.',
        code: 'validation_error',
      );
    }
    if (trimmed.length > maxLength) {
      throw NeedloopException(
        message: '$field must be $maxLength characters or fewer.',
        code: 'validation_error',
      );
    }
    return trimmed;
  }

  /// Trims an optional text field; returns `null` when blank.
  static String? validateOptionalText(
    String? raw, {
    required String field,
    required int maxLength,
  }) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxLength) {
      throw NeedloopException(
        message: '$field must be $maxLength characters or fewer.',
        code: 'validation_error',
      );
    }
    return trimmed;
  }

  /// Constant-time string comparison for opaque tokens.
  static bool constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }
}
