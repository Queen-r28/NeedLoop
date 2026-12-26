import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/room_error.dart';
import 'room_providers.dart';

/// Sorts requests so active `open` items lead, then `claimed`, then `resolved`;
/// urgent active items float to the top, followed by newest first.
List<HelpRequest> sortHelpRequests(Iterable<HelpRequest> items) {
  final list = items.toList();
  int statusRank(HelpRequestStatus status) => switch (status) {
    HelpRequestStatus.open => 0,
    HelpRequestStatus.claimed => 1,
    HelpRequestStatus.resolved => 2,
  };

  list.sort((a, b) {
    final statusCompare = statusRank(a.status).compareTo(statusRank(b.status));
    if (statusCompare != 0) return statusCompare;

    if (a.status != HelpRequestStatus.resolved) {
      final aUrgent = a.urgency == HelpRequestUrgency.urgent ? 0 : 1;
      final bUrgent = b.urgency == HelpRequestUrgency.urgent ? 0 : 1;
      if (aUrgent != bUrgent) return aUrgent.compareTo(bUrgent);
    }

    final timeCompare = b.createdAt.compareTo(a.createdAt);
    if (timeCompare != 0) return timeCompare;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  });
  return list;
}

/// Streams persisted and live help requests for the active room.
///
/// Hydrates immediately via `listRequests` (PostgreSQL) and then listens to
/// `watchRequests` (Serverpod WebSocket stream), deduplicating by `id` so late
/// joiners and reconnects always see an accurate board with zero duplicates.
final helpRequestsProvider = StreamProvider.autoDispose<List<HelpRequest>>((
  ref,
) async* {
  final sessionKey = ref.watch(
    activeSessionProvider.select((s) => (s?.room.id, s?.sessionToken)),
  );
  final roomId = sessionKey.$1;
  final sessionToken = sessionKey.$2;
  if (roomId == null || sessionToken == null) {
    return;
  }

  final apiClient = ref.watch(serverpodClientProvider);
  final byId = <int, HelpRequest>{};

  // Start the live stream first so requests created/updated during listRequests are buffered.
  final liveStream = apiClient.helpRequest.watchRequests(
    roomId: roomId,
    sessionToken: sessionToken,
  );

  final initialRequests = await apiClient.helpRequest.listRequests(
    roomId: roomId,
    sessionToken: sessionToken,
  );
  for (final item in initialRequests) {
    if (item.id != null) {
      byId[item.id!] = item;
    }
  }
  yield sortHelpRequests(byId.values);

  await for (final incoming in liveStream) {
    final id = incoming.id;
    if (id != null) {
      byId[id] = incoming;
    }
    yield sortHelpRequests(byId.values);
  }
});

/// Distinguishes which card button triggered an in-flight mutation.
enum RequestActionKind { claim, resolve }

/// Identifies a request ID and action kind currently in flight.
typedef PendingRequestAction = ({int requestId, RequestActionKind kind});

/// Tracks which request ID and button currently has an in-flight claim/resolve
/// action so only the tapped button shows a spinner.
class PendingRequestActionNotifier extends Notifier<PendingRequestAction?> {
  @override
  PendingRequestAction? build() => null;

  void setPending(PendingRequestAction? action) {
    state = action;
  }
}

final pendingRequestActionProvider =
    NotifierProvider<PendingRequestActionNotifier, PendingRequestAction?>(
      PendingRequestActionNotifier.new,
    );

/// Handles create, claim, and resolve mutations with explicit loading, success,
/// and error states.
class HelpRequestActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> postRequest({
    required String title,
    String? locationHint,
    required HelpRequestCategory category,
    required HelpRequestUrgency urgency,
  }) async {
    final active = ref.read(activeSessionProvider);
    final roomId = active?.room.id;
    if (active == null || roomId == null) {
      state = AsyncError(
        'Join a room before posting a request.',
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .helpRequest
          .createRequest(
            roomId: roomId,
            sessionToken: active.sessionToken,
            title: title,
            locationHint: locationHint,
            category: category,
            urgency: urgency,
          );
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return false;
    }
  }

  /// Claims an open help request on behalf of the current participant.
  ///
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> claimRequest(int requestId) async {
    final active = ref.read(activeSessionProvider);
    if (active == null) {
      const msg = 'Join a room before claiming a request.';
      state = AsyncError(msg, StackTrace.current);
      return msg;
    }

    ref.read(pendingRequestActionProvider.notifier).setPending((
      requestId: requestId,
      kind: RequestActionKind.claim,
    ));
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .helpRequest
          .claimRequest(
            requestId: requestId,
            sessionToken: active.sessionToken,
          );
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingRequestActionProvider)?.requestId == requestId) {
        ref.read(pendingRequestActionProvider.notifier).setPending(null);
      }
    }
  }

  /// Resolves a help request (requester, claimer, or room host).
  ///
  /// Returns `null` on success, or a user-friendly error message on failure.
  Future<String?> resolveRequest(int requestId) async {
    final active = ref.read(activeSessionProvider);
    if (active == null) {
      const msg = 'Join a room before resolving a request.';
      state = AsyncError(msg, StackTrace.current);
      return msg;
    }

    ref.read(pendingRequestActionProvider.notifier).setPending((
      requestId: requestId,
      kind: RequestActionKind.resolve,
    ));
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .helpRequest
          .resolveRequest(
            requestId: requestId,
            sessionToken: active.sessionToken,
          );
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingRequestActionProvider)?.requestId == requestId) {
        ref.read(pendingRequestActionProvider.notifier).setPending(null);
      }
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}

final helpRequestActionProvider =
    AsyncNotifierProvider<HelpRequestActionNotifier, void>(
      HelpRequestActionNotifier.new,
    );
