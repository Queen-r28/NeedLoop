import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/room_error.dart';
import 'auth_providers.dart';
import 'room_providers.dart';

/// Items costing strictly more than ₹5 require return.
const double borrowReturnThresholdRupees = 5.0;

/// Grace period after the owner requests a return before payment activates.
const Duration borrowReturnRequestGracePeriod = Duration(hours: 5);

/// Formats an INR amount cleanly (`₹5`, `₹12.50`, `₹250`).
String formatRupees(double amount) {
  if (amount == amount.roundToDouble()) {
    return '₹${amount.toInt()}';
  }
  return '₹${amount.toStringAsFixed(2)}';
}

/// Returns the earliest timestamp when payment/charging activates for [item]:
/// either the item's return time limit (`dueAt`), or 5 hours after the owner
/// requested a return (`returnRequestedAt + 5 hours`).
DateTime? paymentActivatesAt(BorrowItem item) {
  if (!item.isReturnable || !item.requiresReturn) {
    return null;
  }
  final due = item.dueAt?.toUtc();
  final requestedDeadline = item.returnRequestedAt?.toUtc().add(
    borrowReturnRequestGracePeriod,
  );
  if (due == null) return requestedDeadline;
  if (requestedDeadline == null) return due;
  return requestedDeadline.isBefore(due) ? requestedDeadline : due;
}

/// Whether the payment/charge option is currently unlocked for [item].
bool isPaymentActive(BorrowItem item) {
  if (item.status != BorrowStatus.borrowed) return false;
  final activatesAt = paymentActivatesAt(item);
  if (activatesAt == null) return false;
  return !DateTime.now().toUtc().isBefore(activatesAt);
}

/// Formats remaining time before payment activates (e.g., `4h 12m`, `35m`).
String formatDurationCompact(Duration duration) {
  if (duration.isNegative || duration.inSeconds <= 0) return 'now';
  final days = duration.inDays;
  final hours = duration.inHours.remainder(24);
  final mins = duration.inMinutes.remainder(60);
  if (days > 0) return hours > 0 ? '${days}d ${hours}h' : '${days}d';
  if (hours > 0) return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  return mins <= 0 ? 'less than 1m' : '${mins}m';
}

/// Formats a due date relative to now for borrow cards.
String formatDueLabel(DateTime? dueAt) {
  if (dueAt == null) return '';
  final diff = dueAt.toUtc().difference(DateTime.now().toUtc());
  if (diff.isNegative) return 'Time limit passed';
  return 'Return within ${formatDurationCompact(diff)}';
}

/// Formats a return window chip label (`1 hour`, `5 hours`, `3 days`, etc.).
String formatReturnWindowLabel(int hours) {
  if (hours < 24) {
    return hours == 1 ? '1 hour' : '$hours hours';
  }
  final days = hours ~/ 24;
  return days == 1 ? '1 day' : '$days days';
}

/// Fetches all persisted borrow & return activity for the signed-in user.
///
/// The server automatically sweeps unreturned `> ₹5` items that have passed
/// their time limit or 5 hours after the owner requested a return.
final borrowActivityProvider = FutureProvider.autoDispose<List<BorrowItem>>((
  ref,
) async {
  final isAuthed = ref.watch(isAuthenticatedProvider);
  if (!isAuthed) return const <BorrowItem>[];
  final apiClient = ref.watch(serverpodClientProvider);
  return apiClient.borrow.listMyActivity();
});

/// Fetches the signed-in user's live account due balance & itemized charge log.
final accountSummaryProvider = FutureProvider.autoDispose<AccountSummary?>((
  ref,
) async {
  final isAuthed = ref.watch(isAuthenticatedProvider);
  if (!isAuthed) return null;
  final apiClient = ref.watch(serverpodClientProvider);
  return apiClient.borrow.getAccountSummary();
});

/// Tracks which borrow record ID currently has an in-flight mutation.
class PendingBorrowItemIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setPending(int? id) => state = id;
}

final pendingBorrowItemIdProvider =
    NotifierProvider<PendingBorrowItemIdNotifier, int?>(
      PendingBorrowItemIdNotifier.new,
    );

/// Controls recording, requesting return, returning, charging unreturned items,
/// settling, and deleting borrow ledger entries.
class BorrowActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  void _refreshAll() {
    ref.invalidate(borrowActivityProvider);
    ref.invalidate(accountSummaryProvider);
  }

  Future<BorrowItem?> recordBorrow({
    required String itemName,
    required String borrowerName,
    String? borrowerEmail,
    required double costRupees,
    String? notes,
    int? roomId,
    int returnWindowHours = 24 * 7,
    bool? isReturnable,
    bool nonReturnableConfirmed = false,
  }) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(serverpodClientProvider)
          .borrow
          .recordBorrow(
            itemName: itemName,
            borrowerName: borrowerName,
            borrowerEmail:
                (borrowerEmail != null && borrowerEmail.trim().isNotEmpty)
                ? borrowerEmail.trim()
                : null,
            costRupees: costRupees,
            notes: (notes != null && notes.trim().isNotEmpty)
                ? notes.trim()
                : null,
            roomId: roomId,
            returnWindowDays: (returnWindowHours / 24).ceil().clamp(1, 90),
            returnWindowHours: returnWindowHours,
            isReturnable: isReturnable,
            nonReturnableConfirmed: nonReturnableConfirmed,
          );
      _refreshAll();
      state = const AsyncData(null);
      return created;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return null;
    }
  }

  /// Owner requests the item back, starting the 5-hour grace period before
  /// payment activates.
  Future<String?> requestReturn(int borrowItemId) async {
    ref.read(pendingBorrowItemIdProvider.notifier).setPending(borrowItemId);
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .borrow
          .requestReturn(borrowItemId: borrowItemId);
      _refreshAll();
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingBorrowItemIdProvider) == borrowItemId) {
        ref.read(pendingBorrowItemIdProvider.notifier).setPending(null);
      }
    }
  }

  Future<String?> markReturned(int borrowItemId) async {
    ref.read(pendingBorrowItemIdProvider.notifier).setPending(borrowItemId);
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .borrow
          .markReturned(borrowItemId: borrowItemId);
      _refreshAll();
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingBorrowItemIdProvider) == borrowItemId) {
        ref.read(pendingBorrowItemIdProvider.notifier).setPending(null);
      }
    }
  }

  /// Charges the exact product cost to the friend's account (only permitted
  /// after 5 hours from a return request OR once the return time limit passes).
  Future<String?> chargeUnreturnedItem(
    int borrowItemId, {
    String? reason,
  }) async {
    ref.read(pendingBorrowItemIdProvider.notifier).setPending(borrowItemId);
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .borrow
          .chargeUnreturnedItem(borrowItemId: borrowItemId, reason: reason);
      _refreshAll();
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingBorrowItemIdProvider) == borrowItemId) {
        ref.read(pendingBorrowItemIdProvider.notifier).setPending(null);
      }
    }
  }

  /// Owner confirms the friend paid back an automatically charged amount.
  Future<String?> markChargeSettled(int borrowItemId) async {
    ref.read(pendingBorrowItemIdProvider.notifier).setPending(borrowItemId);
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .borrow
          .markChargeSettled(borrowItemId: borrowItemId);
      _refreshAll();
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingBorrowItemIdProvider) == borrowItemId) {
        ref.read(pendingBorrowItemIdProvider.notifier).setPending(null);
      }
    }
  }

  Future<String?> deleteRecord(int borrowItemId) async {
    ref.read(pendingBorrowItemIdProvider.notifier).setPending(borrowItemId);
    state = const AsyncLoading();
    try {
      await ref
          .read(serverpodClientProvider)
          .borrow
          .deleteRecord(borrowItemId: borrowItemId);
      _refreshAll();
      state = const AsyncData(null);
      return null;
    } catch (error, stackTrace) {
      final message = formatNeedloopError(error);
      state = AsyncError(message, stackTrace);
      return message;
    } finally {
      if (ref.read(pendingBorrowItemIdProvider) == borrowItemId) {
        ref.read(pendingBorrowItemIdProvider.notifier).setPending(null);
      }
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}

final borrowActionProvider = AsyncNotifierProvider<BorrowActionNotifier, void>(
  BorrowActionNotifier.new,
);
