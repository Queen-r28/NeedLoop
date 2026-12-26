import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/room_error.dart';
import 'auth_providers.dart';
import 'room_providers.dart';

/// Items costing strictly more than ₹5 require return.
const double borrowReturnThresholdRupees = 5.0;

/// Formats an INR amount cleanly (`₹5`, `₹12.50`, `₹250`).
String formatRupees(double amount) {
  if (amount == amount.roundToDouble()) {
    return '₹${amount.toInt()}';
  }
  return '₹${amount.toStringAsFixed(2)}';
}

/// Fetches all persisted borrow & return activity for the signed-in user.
final borrowActivityProvider = FutureProvider.autoDispose<List<BorrowItem>>((
  ref,
) async {
  final isAuthed = ref.watch(isAuthenticatedProvider);
  if (!isAuthed) return const <BorrowItem>[];
  final apiClient = ref.watch(serverpodClientProvider);
  return apiClient.borrow.listMyActivity();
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

/// Controls recording, returning, and deleting borrow ledger entries.
class BorrowActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<BorrowItem?> recordBorrow({
    required String itemName,
    required String borrowerName,
    String? borrowerEmail,
    required double costRupees,
    String? notes,
    int? roomId,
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
          );
      ref.invalidate(borrowActivityProvider);
      state = const AsyncData(null);
      return created;
    } catch (error, stackTrace) {
      state = AsyncError(formatNeedloopError(error), stackTrace);
      return null;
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
      ref.invalidate(borrowActivityProvider);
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
      ref.invalidate(borrowActivityProvider);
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
