import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../client.dart';
import '../core/room_error.dart';
import 'help_request_providers.dart';

/// Provides the shared Serverpod [Client] initialized in `main()`.
final serverpodClientProvider = Provider<Client>((ref) => client);

/// Holds the caller's active room session (`room`, `participant`, `sessionToken`).
class ActiveSessionNotifier extends Notifier<JoinResult?> {
  @override
  JoinResult? build() => null;

  void setSession(JoinResult session) {
    state = session;
  }

  void updateRoom(Room room) {
    final current = state;
    if (current == null || current.room.id != room.id) return;
    final prev = current.room;
    if (prev.status == room.status &&
        prev.title == room.title &&
        prev.startedAt == room.startedAt &&
        prev.endedAt == room.endedAt) {
      return;
    }
    state = JoinResult(
      room: room,
      participant: current.participant,
      sessionToken: current.sessionToken,
    );
  }

  void clear() {
    state = null;
  }
}

final activeSessionProvider =
    NotifierProvider<ActiveSessionNotifier, JoinResult?>(
      ActiveSessionNotifier.new,
    );

/// Holds the final [RoomSummary] when a room ends so the Session Ended screen
/// renders exact stats immediately without an extra network round trip.
class EndedRoomSummaryNotifier extends Notifier<RoomSummary?> {
  @override
  RoomSummary? build() => null;

  void setSummary(RoomSummary summary) {
    state = summary;
  }

  void clear() {
    state = null;
  }
}

final endedRoomSummaryProvider =
    NotifierProvider<EndedRoomSummaryNotifier, RoomSummary?>(
      EndedRoomSummaryNotifier.new,
    );

/// Builds a fallback summary from a [RoomSnapshot] if a room was already ended
/// before this client received a live `roomEnded` event.
RoomSummary summaryFromSnapshot(RoomSnapshot snapshot) {
  final requests = snapshot.helpRequests;
  return RoomSummary(
    room: snapshot.room,
    participantCount: snapshot.participants.length,
    totalRequests: requests.length,
    openRequests: requests
        .where((r) => r.status == HelpRequestStatus.open)
        .length,
    claimedRequests: requests
        .where((r) => r.status == HelpRequestStatus.claimed)
        .length,
    resolvedRequests: requests
        .where((r) => r.status == HelpRequestStatus.resolved)
        .length,
  );
}

/// Handles create / join / start / end / cleanup RPC actions with explicit
/// loading, success, and error states.
class RoomActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> createRoom({
    required String title,
    required String nickname,
  }) async {
    state = const AsyncLoading();
    try {
      final result = await ref
          .read(serverpodClientProvider)
          .room
          .createRoom(title: title, nickname: nickname);
      ref.read(endedRoomSummaryProvider.notifier).clear();
      ref.read(activeSessionProvider.notifier).setSession(result);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return false;
    }
  }

  Future<bool> joinRoom({
    required String code,
    required String nickname,
  }) async {
    state = const AsyncLoading();
    try {
      final result = await ref
          .read(serverpodClientProvider)
          .room
          .joinRoom(code: code, nickname: nickname);
      ref.read(endedRoomSummaryProvider.notifier).clear();
      ref.read(activeSessionProvider.notifier).setSession(result);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return false;
    }
  }

  Future<bool> startRoom() async {
    final active = ref.read(activeSessionProvider);
    final roomId = active?.room.id;
    if (active == null || roomId == null) {
      state = AsyncError('No active room found.', StackTrace.current);
      return false;
    }

    state = const AsyncLoading();
    try {
      final updatedRoom = await ref
          .read(serverpodClientProvider)
          .room
          .startRoom(
            roomId: roomId,
            sessionToken: active.sessionToken,
          );
      ref.read(activeSessionProvider.notifier).updateRoom(updatedRoom);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return false;
    }
  }

  /// Host-only action ending the active room and broadcasting the summary live.
  ///
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> endRoom() async {
    final active = ref.read(activeSessionProvider);
    final roomId = active?.room.id;
    if (active == null || roomId == null) {
      const msg = 'No active room found.';
      state = AsyncError(msg, StackTrace.current);
      return msg;
    }

    state = const AsyncLoading();
    try {
      final summary = await ref
          .read(serverpodClientProvider)
          .room
          .endRoom(
            roomId: roomId,
            sessionToken: active.sessionToken,
          );
      ref.read(endedRoomSummaryProvider.notifier).setSummary(summary);
      ref.read(activeSessionProvider.notifier).updateRoom(summary.room);
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    }
  }

  /// Host-only cleanup deleting the ended room (and cascading participants and
  /// help requests) from PostgreSQL, then clearing local session state.
  ///
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> deleteEndedRoomAndExit() async {
    final active = ref.read(activeSessionProvider);
    final roomId = active?.room.id;
    if (active == null || roomId == null) {
      leaveRoom();
      return null;
    }

    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .room
          .deleteEndedRoom(
            roomId: roomId,
            sessionToken: active.sessionToken,
          );
      state = const AsyncData(null);
      leaveRoom();
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }

  void leaveRoom() {
    state = const AsyncData(null);
    ref.read(endedRoomSummaryProvider.notifier).clear();
    ref.read(activeSessionProvider.notifier).clear();
  }
}

final roomActionProvider = AsyncNotifierProvider<RoomActionNotifier, void>(
  RoomActionNotifier.new,
);

/// Streams live [RoomSnapshot] updates from PostgreSQL + Serverpod WebSocket events.
///
/// Handles initial snapshot hydration (for late joiners / reconnects),
/// deduplicates incremental `participantJoined` events by participant ID, and
/// pushes final stats to [endedRoomSummaryProvider] when `roomEnded` arrives.
final roomLiveStateProvider = StreamProvider.autoDispose<RoomSnapshot>((
  ref,
) async* {
  // Select only the room identity + token so room status updates do not
  // tear down and reconnect the WebSocket stream in a loop.
  final sessionKey = ref.watch(
    activeSessionProvider.select((s) => (s?.room.id, s?.sessionToken)),
  );
  final roomId = sessionKey.$1;
  final sessionToken = sessionKey.$2;
  if (roomId == null || sessionToken == null) {
    return;
  }

  final active = ref.read(activeSessionProvider);
  if (active == null) return;

  final apiClient = ref.watch(serverpodClientProvider);
  var currentSnapshot = RoomSnapshot(
    room: active.room,
    participants: [active.participant],
    helpRequests: const [],
  );

  final eventStream = apiClient.room.watchRoom(
    roomId: roomId,
    sessionToken: sessionToken,
  );

  await for (final event in eventStream) {
    switch (event.type) {
      case RoomEventType.snapshot:
        final snapshot = event.snapshot;
        if (snapshot != null) {
          currentSnapshot = snapshot.copyWith(
            helpRequests: sortHelpRequests(snapshot.helpRequests),
          );
          if (snapshot.room.status == RoomStatus.ended) {
            ref
                .read(endedRoomSummaryProvider.notifier)
                .setSummary(summaryFromSnapshot(currentSnapshot));
          }
          ref.read(activeSessionProvider.notifier).updateRoom(snapshot.room);
          yield currentSnapshot;
        }
      case RoomEventType.roomUpdated:
        final room = event.room;
        if (room != null) {
          currentSnapshot = currentSnapshot.copyWith(room: room);
          ref.read(activeSessionProvider.notifier).updateRoom(room);
          yield currentSnapshot;
        }
      case RoomEventType.roomEnded:
        final room = event.room;
        if (room != null) {
          currentSnapshot = currentSnapshot.copyWith(room: room);
          final summary = event.summary ?? summaryFromSnapshot(currentSnapshot);
          ref.read(endedRoomSummaryProvider.notifier).setSummary(summary);
          ref.read(activeSessionProvider.notifier).updateRoom(room);
          yield currentSnapshot;
        }
      case RoomEventType.participantJoined:
        final participant = event.participant;
        if (participant != null) {
          final alreadyPresent = currentSnapshot.participants.any(
            (p) => p.id != null && p.id == participant.id,
          );
          final updatedParticipants = alreadyPresent
              ? currentSnapshot.participants
              : [...currentSnapshot.participants, participant];
          currentSnapshot = currentSnapshot.copyWith(
            room: event.room ?? currentSnapshot.room,
            participants: updatedParticipants,
          );
          yield currentSnapshot;
        }
      case RoomEventType.participantLeft:
        final participant = event.participant;
        if (participant != null) {
          final updatedParticipants = currentSnapshot.participants
              .where((p) => p.id != participant.id)
              .toList();
          currentSnapshot = currentSnapshot.copyWith(
            room: event.room ?? currentSnapshot.room,
            participants: updatedParticipants,
          );
          yield currentSnapshot;
        }
      case RoomEventType.helpRequestCreated:
      case RoomEventType.helpRequestUpdated:
        final request = event.helpRequest;
        if (request != null) {
          final byId = <int, HelpRequest>{
            for (final item in currentSnapshot.helpRequests)
              if (item.id != null) item.id!: item,
          };
          if (request.id != null) {
            byId[request.id!] = request;
          }
          currentSnapshot = currentSnapshot.copyWith(
            room: event.room ?? currentSnapshot.room,
            helpRequests: sortHelpRequests(byId.values),
          );
          yield currentSnapshot;
        }
    }
  }
});
