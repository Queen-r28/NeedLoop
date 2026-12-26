import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../services/room_auth.dart';

/// Tracks items lent between friends with cost-based return rules and automatic
/// account charging.
///
/// Requires authentication so all borrow/return activity and due balances are
/// securely tied to user accounts and persisted in PostgreSQL.
/// - Items costing strictly above ₹5 (`costRupees > 5`) require return.
/// - If unreturned past `dueAt` or marked unable to return, the **exact**
///   `costRupees` is automatically appended to the friend's account charge
///   ledger (never a random amount, and protected against double-charging by a
///   row lock + unique database index).
class BorrowEndpoint extends Endpoint {
  static const double returnThresholdRupees = 5.0;
  static const Duration returnRequestGracePeriod = Duration(hours: 5);
  static const double _maxCostRupees = 1000000.0;
  static const int _maxItemNameLength = 80;
  static const int _maxBorrowerNameLength = 40;
  static const int _maxNotesLength = 160;
  static const int _minReturnWindowDays = 1;
  static const int _maxReturnWindowDays = 90;
  static const int _minReturnWindowHours = 1;
  static const int _maxReturnWindowHours = 90 * 24;
  static const int _defaultReturnWindowDays = 7;
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  bool get requireLogin => true;

  /// Records a borrowed item for the signed-in owner.
  ///
  /// - If [isReturnable] is omitted, defaults to `costRupees > 5`.
  /// - If explicitly marked non-returnable (`isReturnable == false`),
  ///   [nonReturnableConfirmed] must be `true` so approval is validated on the
  ///   server; no time limit or payment request is activated.
  /// - If returnable (`true`), the time limit (`returnWindowHours` /
  ///   `returnWindowDays`) and 5-hour return-request payment flow are activated.
  Future<BorrowItem> recordBorrow(
    Session session, {
    required String itemName,
    required String borrowerName,
    String? borrowerEmail,
    required double costRupees,
    String? notes,
    int? roomId,
    int returnWindowDays = _defaultReturnWindowDays,
    int? returnWindowHours,
    bool? isReturnable,
    bool nonReturnableConfirmed = false,
  }) async {
    final ownerUserId = _requireAuthUserId(session);
    final ownerProfile = await _tryLoadUserProfile(session);
    final ownerName = _resolveDisplayName(ownerProfile);

    final cleanItemName = RoomAuth.validateRequiredText(
      itemName,
      field: 'Item name',
      maxLength: _maxItemNameLength,
    );
    final cleanBorrowerName = RoomAuth.validateRequiredText(
      borrowerName,
      field: "Friend's name",
      maxLength: _maxBorrowerNameLength,
    );
    final cleanNotes = RoomAuth.validateOptionalText(
      notes,
      field: 'Notes',
      maxLength: _maxNotesLength,
    );

    if (costRupees.isNaN ||
        costRupees.isInfinite ||
        costRupees < 0 ||
        costRupees > _maxCostRupees) {
      throw NeedloopException(
        message: 'Enter a valid cost between ₹0 and ₹10,00,000.',
        code: 'validation_error',
      );
    }

    final int effectiveHours;
    if (returnWindowHours != null) {
      if (returnWindowHours < _minReturnWindowHours ||
          returnWindowHours > _maxReturnWindowHours) {
        throw NeedloopException(
          message:
              'Return time limit must be between $_minReturnWindowHours hour and $_maxReturnWindowDays days.',
          code: 'validation_error',
        );
      }
      effectiveHours = returnWindowHours;
    } else {
      if (returnWindowDays < _minReturnWindowDays ||
          returnWindowDays > _maxReturnWindowDays) {
        throw NeedloopException(
          message:
              'Return window must be between $_minReturnWindowDays and $_maxReturnWindowDays days.',
          code: 'validation_error',
        );
      }
      effectiveHours = returnWindowDays * 24;
    }

    final normalizedCost = (costRupees * 100).roundToDouble() / 100;

    String? cleanEmail;
    UuidValue? borrowerUserId;
    final rawEmail = borrowerEmail?.trim().toLowerCase();
    if (rawEmail != null && rawEmail.isNotEmpty) {
      if (!_emailPattern.hasMatch(rawEmail)) {
        throw NeedloopException(
          message: "Enter a valid email address for your friend.",
          code: 'validation_error',
        );
      }
      cleanEmail = rawEmail;
      borrowerUserId = await _tryFindUserIdByEmail(session, cleanEmail);
    }

    if (roomId != null) {
      final room = await Room.db.findById(session, roomId);
      if (room == null) {
        throw NeedloopException(
          message: 'Linked room no longer exists.',
          code: 'room_not_found',
        );
      }
    }

    final effectiveIsReturnable =
        isReturnable ?? (normalizedCost > returnThresholdRupees);
    if (!effectiveIsReturnable &&
        isReturnable == false &&
        !nonReturnableConfirmed) {
      throw NeedloopException(
        message:
            'Please confirm and approve that this product is non-returnable.',
        code: 'confirmation_required',
      );
    }

    final requiresReturn = effectiveIsReturnable;
    final status = requiresReturn ? BorrowStatus.borrowed : BorrowStatus.kept;
    final now = DateTime.now().toUtc();
    final dueAt = requiresReturn
        ? now.add(Duration(hours: effectiveHours))
        : null;
    final confirmedAt = !effectiveIsReturnable ? now : null;

    return BorrowItem.db.insertRow(
      session,
      BorrowItem(
        ownerUserId: ownerUserId,
        ownerName: ownerName,
        borrowerName: cleanBorrowerName,
        borrowerUserId: borrowerUserId,
        borrowerEmail: cleanEmail,
        itemName: cleanItemName,
        costRupees: normalizedCost,
        isReturnable: effectiveIsReturnable,
        nonReturnableConfirmedAt: confirmedAt,
        requiresReturn: requiresReturn,
        status: status,
        notes: cleanNotes,
        roomId: roomId,
        borrowedAt: now,
        dueAt: dueAt,
        updatedAt: now,
      ),
    );
  }

  /// Marks a borrowed item as returned (owner-only, locked, idempotent).
  Future<BorrowItem> markReturned(
    Session session, {
    required int borrowItemId,
  }) async {
    final callerUserId = _requireAuthUserId(session);

    return session.db.transaction<BorrowItem>((tx) async {
      final item = await BorrowItem.db.findById(
        session,
        borrowItemId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (item == null || item.id == null) {
        throw NeedloopException(
          message: 'Borrow record not found.',
          code: 'not_found',
        );
      }
      if (item.ownerUserId != callerUserId) {
        throw NeedloopException(
          message: 'Only the item owner can mark this item returned.',
          code: 'forbidden',
        );
      }
      if (item.status == BorrowStatus.returned) {
        return item;
      }

      final now = DateTime.now().toUtc();

      // If this item had an unsettled automatic charge and the friend later
      // returns the actual product, settle the charge cleanly.
      if (item.status == BorrowStatus.charged) {
        final existingCharge = await UserAccountCharge.db.findFirstRow(
          session,
          where: (t) => t.borrowItemId.equals(item.id!),
          lockMode: LockMode.forUpdate,
          transaction: tx,
        );
        if (existingCharge != null && !existingCharge.isSettled) {
          await UserAccountCharge.db.updateRow(
            session,
            existingCharge.copyWith(isSettled: true, settledAt: now),
            transaction: tx,
          );
        }
      }

      return BorrowItem.db.updateRow(
        session,
        item.copyWith(
          status: BorrowStatus.returned,
          returnedAt: now,
          settledAt: item.status == BorrowStatus.charged ? now : item.settledAt,
          updatedAt: now,
        ),
        transaction: tx,
      );
    });
  }

  /// Owner requests the borrowed `> ₹5` item back, starting the 5-hour grace
  /// period before payment/charging activates.
  Future<BorrowItem> requestReturn(
    Session session, {
    required int borrowItemId,
  }) async {
    final callerUserId = _requireAuthUserId(session);

    return session.db.transaction<BorrowItem>((tx) async {
      final item = await BorrowItem.db.findById(
        session,
        borrowItemId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (item == null || item.id == null) {
        throw NeedloopException(
          message: 'Borrow record not found.',
          code: 'not_found',
        );
      }
      if (item.ownerUserId != callerUserId) {
        throw NeedloopException(
          message: 'Only the item owner can request a return.',
          code: 'forbidden',
        );
      }
      if (!item.isReturnable || !item.requiresReturn) {
        throw NeedloopException(
          message:
              'This product is marked non-returnable — no return or payment request is activated.',
          code: 'not_returnable',
        );
      }
      if (item.status != BorrowStatus.borrowed) {
        throw NeedloopException(
          message: 'Only active borrowed items can have a return requested.',
          code: 'invalid_state',
        );
      }
      if (item.returnRequestedAt != null) {
        return item;
      }

      final now = DateTime.now().toUtc();
      return BorrowItem.db.updateRow(
        session,
        item.copyWith(returnRequestedAt: now, updatedAt: now),
        transaction: tx,
      );
    });
  }

  /// Marks an unreturned `> ₹5` item as unable to return and automatically
  /// appends the **exact product cost** (`costRupees`) to the friend's account.
  ///
  /// Enforces the activation rule: payment activates ONLY when at least 5 hours
  /// have passed since [requestReturn] OR the item's return time limit (`dueAt`)
  /// has expired.
  Future<UserAccountCharge> chargeUnreturnedItem(
    Session session, {
    required int borrowItemId,
    String? reason,
  }) async {
    final callerUserId = _requireAuthUserId(session);
    final cleanReason =
        RoomAuth.validateOptionalText(
          reason,
          field: 'Reason',
          maxLength: 120,
        ) ??
        'Unable to return item (cost charged automatically)';

    return _applyChargeToAccount(
      session,
      borrowItemId: borrowItemId,
      requiredOwnerUserId: callerUserId,
      reason: cleanReason,
    );
  }

  /// Owner confirms the friend has paid/settled an automatically charged item.
  Future<UserAccountCharge> markChargeSettled(
    Session session, {
    required int borrowItemId,
  }) async {
    final callerUserId = _requireAuthUserId(session);

    return session.db.transaction<UserAccountCharge>((tx) async {
      final item = await BorrowItem.db.findById(
        session,
        borrowItemId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (item == null || item.id == null) {
        throw NeedloopException(
          message: 'Borrow record not found.',
          code: 'not_found',
        );
      }
      if (item.ownerUserId != callerUserId) {
        throw NeedloopException(
          message: 'Only the item owner can mark a charge paid.',
          code: 'forbidden',
        );
      }

      final charge = await UserAccountCharge.db.findFirstRow(
        session,
        where: (t) => t.borrowItemId.equals(borrowItemId),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (charge == null) {
        throw NeedloopException(
          message: 'No charge exists for this item.',
          code: 'not_found',
        );
      }
      if (charge.isSettled) {
        return charge;
      }

      final now = DateTime.now().toUtc();
      await BorrowItem.db.updateRow(
        session,
        item.copyWith(settledAt: now, updatedAt: now),
        transaction: tx,
      );
      return UserAccountCharge.db.updateRow(
        session,
        charge.copyWith(isSettled: true, settledAt: now),
        transaction: tx,
      );
    });
  }

  /// Automatically sweeps any overdue unreturned `> ₹5` items involving the
  /// signed-in user, appends their exact cost to the friend's account, and
  /// returns the list of newly created charges.
  Future<List<UserAccountCharge>> processOverdueCharges(
    Session session,
  ) async {
    final callerUserId = _requireAuthUserId(session);
    final profile = await _tryLoadUserProfile(session);
    final callerEmail = profile?.email?.trim().toLowerCase();
    await _linkPendingRecordsForUser(session, callerUserId, callerEmail);
    return _sweepOverdueForUser(session, callerUserId, callerEmail);
  }

  /// Lists all borrow activity involving the signed-in user after automatically
  /// linking email-matched records and charging any overdue `> ₹5` items.
  Future<List<BorrowItem>> listMyActivity(Session session) async {
    final callerUserId = _requireAuthUserId(session);
    final profile = await _tryLoadUserProfile(session);
    final callerEmail = profile?.email?.trim().toLowerCase();

    await _linkPendingRecordsForUser(session, callerUserId, callerEmail);
    await _sweepOverdueForUser(session, callerUserId, callerEmail);

    return BorrowItem.db.find(
      session,
      where: (t) {
        final base =
            t.ownerUserId.equals(callerUserId) |
            t.borrowerUserId.equals(callerUserId);
        if (callerEmail != null && callerEmail.isNotEmpty) {
          return base | t.borrowerEmail.equals(callerEmail);
        }
        return base;
      },
      orderByList: (t) => [t.borrowedAt.desc(), t.id.desc()],
    );
  }

  /// Returns the caller's live account due balance and itemized charge ledger.
  ///
  /// Automatically processes any overdue unreturned `> ₹5` items first so the
  /// account balance is always up to date.
  Future<AccountSummary> getAccountSummary(Session session) async {
    final callerUserId = _requireAuthUserId(session);
    final profile = await _tryLoadUserProfile(session);
    final callerEmail = profile?.email?.trim().toLowerCase();

    await _linkPendingRecordsForUser(session, callerUserId, callerEmail);
    await _sweepOverdueForUser(session, callerUserId, callerEmail);

    final charges = await UserAccountCharge.db.find(
      session,
      where: (t) {
        final base =
            t.debtorUserId.equals(callerUserId) |
            t.ownerUserId.equals(callerUserId);
        if (callerEmail != null && callerEmail.isNotEmpty) {
          return base | t.debtorEmail.equals(callerEmail);
        }
        return base;
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );

    final pendingReturnCount = await BorrowItem.db.count(
      session,
      where: (t) =>
          (t.ownerUserId.equals(callerUserId) |
              t.borrowerUserId.equals(callerUserId)) &
          t.status.equals(BorrowStatus.borrowed) &
          t.requiresReturn.equals(true),
    );

    var dueToPay = 0.0;
    var owedToMe = 0.0;
    for (final charge in charges) {
      if (charge.isSettled) continue;
      final isDebtor =
          charge.debtorUserId == callerUserId ||
          (callerEmail != null &&
              callerEmail.isNotEmpty &&
              charge.debtorEmail == callerEmail);
      if (isDebtor) {
        dueToPay += charge.amountRupees;
      }
      if (charge.ownerUserId == callerUserId && !isDebtor) {
        owedToMe += charge.amountRupees;
      }
    }

    return AccountSummary(
      totalDueToPayRupees: _roundCurrency(dueToPay),
      totalOwedToMeRupees: _roundCurrency(owedToMe),
      pendingReturnCount: pendingReturnCount,
      charges: charges,
    );
  }

  /// Deletes a borrow record owned by the signed-in user (cascades any charge).
  Future<bool> deleteRecord(
    Session session, {
    required int borrowItemId,
  }) async {
    final callerUserId = _requireAuthUserId(session);

    return session.db.transaction<bool>((tx) async {
      final item = await BorrowItem.db.findById(
        session,
        borrowItemId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (item == null || item.id == null) {
        throw NeedloopException(
          message: 'Borrow record not found.',
          code: 'not_found',
        );
      }
      if (item.ownerUserId != callerUserId) {
        throw NeedloopException(
          message: 'Only the item owner can delete this record.',
          code: 'forbidden',
        );
      }

      await BorrowItem.db.deleteRow(session, item, transaction: tx);
      return true;
    });
  }

  Future<UserAccountCharge> _applyChargeToAccount(
    Session session, {
    required int borrowItemId,
    UuidValue? requiredOwnerUserId,
    required String reason,
  }) async {
    return session.db.transaction<UserAccountCharge>((tx) async {
      final item = await BorrowItem.db.findById(
        session,
        borrowItemId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (item == null || item.id == null) {
        throw NeedloopException(
          message: 'Borrow record not found.',
          code: 'not_found',
        );
      }
      if (requiredOwnerUserId != null &&
          item.ownerUserId != requiredOwnerUserId) {
        throw NeedloopException(
          message: 'Only the item owner can charge an unreturned item.',
          code: 'forbidden',
        );
      }
      if (!item.isReturnable || !item.requiresReturn) {
        throw NeedloopException(
          message:
              'This product is marked non-returnable and cannot be charged.',
          code: 'not_chargeable',
        );
      }
      if (item.status == BorrowStatus.returned) {
        throw NeedloopException(
          message: 'This item has already been returned.',
          code: 'already_returned',
        );
      }

      // Idempotency: return the existing charge instead of double-charging.
      final existingCharge = await UserAccountCharge.db.findFirstRow(
        session,
        where: (t) => t.borrowItemId.equals(item.id!),
        transaction: tx,
      );
      if (existingCharge != null) {
        return existingCharge;
      }

      final now = DateTime.now().toUtc();
      final activatesAt = _paymentActivatesAt(item);
      if (activatesAt == null || now.isBefore(activatesAt)) {
        final remaining = activatesAt != null
            ? activatesAt.difference(now)
            : returnRequestGracePeriod;
        final hours = remaining.inHours;
        final mins = remaining.inMinutes.remainder(60);
        final waitText = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';
        final detail = item.returnRequestedAt != null
            ? 'Payment activates in $waitText (5 hours after your return request, or when the return time limit passes).'
            : 'Request a return first (activates after 5 hours) or wait until the return time limit passes ($waitText left).';
        throw NeedloopException(
          message: detail,
          code: 'payment_not_active',
        );
      }

      final exactCost = _roundCurrency(item.costRupees);

      await BorrowItem.db.updateRow(
        session,
        item.copyWith(
          status: BorrowStatus.charged,
          chargedAmountRupees: exactCost,
          chargedAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );

      return UserAccountCharge.db.insertRow(
        session,
        UserAccountCharge(
          borrowItemId: item.id!,
          debtorUserId: item.borrowerUserId,
          debtorEmail: item.borrowerEmail,
          debtorName: item.borrowerName,
          ownerUserId: item.ownerUserId,
          ownerName: item.ownerName,
          itemName: item.itemName,
          amountRupees: exactCost,
          reason: reason,
          isSettled: false,
          createdAt: now,
        ),
        transaction: tx,
      );
    });
  }

  /// Returns the earliest timestamp when payment/charging activates for [item]:
  /// either the item's return time limit (`dueAt`), or 5 hours after the owner
  /// requested a return (`returnRequestedAt + 5 hours`).
  DateTime? _paymentActivatesAt(BorrowItem item) {
    final due = item.dueAt?.toUtc();
    final requestedDeadline = item.returnRequestedAt?.toUtc().add(
      returnRequestGracePeriod,
    );
    if (due == null) return requestedDeadline;
    if (requestedDeadline == null) return due;
    return requestedDeadline.isBefore(due) ? requestedDeadline : due;
  }

  Future<List<UserAccountCharge>> _sweepOverdueForUser(
    Session session,
    UuidValue callerUserId,
    String? callerEmail,
  ) async {
    final now = DateTime.now().toUtc();
    final requestCutoff = now.subtract(returnRequestGracePeriod);
    final overdue = await BorrowItem.db.find(
      session,
      where: (t) {
        final involvesCaller = (callerEmail != null && callerEmail.isNotEmpty)
            ? (t.ownerUserId.equals(callerUserId) |
                  t.borrowerUserId.equals(callerUserId) |
                  t.borrowerEmail.equals(callerEmail))
            : (t.ownerUserId.equals(callerUserId) |
                  t.borrowerUserId.equals(callerUserId));
        final expiredByTimeLimit = t.dueAt < now;
        final expiredByReturnRequest = t.returnRequestedAt < requestCutoff;
        return involvesCaller &
            t.status.equals(BorrowStatus.borrowed) &
            t.requiresReturn.equals(true) &
            (expiredByTimeLimit | expiredByReturnRequest);
      },
    );

    final created = <UserAccountCharge>[];
    for (final item in overdue) {
      final id = item.id;
      if (id == null) continue;
      final byRequest =
          item.returnRequestedAt != null &&
          !now.isBefore(
            item.returnRequestedAt!.toUtc().add(returnRequestGracePeriod),
          );
      final reason = byRequest
          ? 'Auto-charged: not returned within 5 hours of return request'
          : 'Auto-charged: unreturned past return time limit';
      final charge = await _applyChargeToAccount(
        session,
        borrowItemId: id,
        reason: reason,
      );
      created.add(charge);
    }
    return created;
  }

  /// Links any unlinked borrow records or charges matching the caller's email
  /// so charges automatically appear in the friend's account when they sign in.
  Future<void> _linkPendingRecordsForUser(
    Session session,
    UuidValue callerUserId,
    String? callerEmail,
  ) async {
    if (callerEmail == null || callerEmail.isEmpty) return;

    final unlinkedItems = await BorrowItem.db.find(
      session,
      where: (t) =>
          t.borrowerEmail.equals(callerEmail) & t.borrowerUserId.equals(null),
    );
    for (final item in unlinkedItems) {
      await BorrowItem.db.updateRow(
        session,
        item.copyWith(borrowerUserId: callerUserId),
      );
    }

    final unlinkedCharges = await UserAccountCharge.db.find(
      session,
      where: (t) =>
          t.debtorEmail.equals(callerEmail) & t.debtorUserId.equals(null),
    );
    for (final charge in unlinkedCharges) {
      await UserAccountCharge.db.updateRow(
        session,
        charge.copyWith(debtorUserId: callerUserId),
      );
    }
  }

  double _roundCurrency(double amount) => (amount * 100).roundToDouble() / 100;

  Future<UserProfileModel?> _tryLoadUserProfile(Session session) async {
    try {
      return await session.authenticated?.userProfile(session);
    } on StateError {
      // AuthServices is not initialized inside lightweight withServerpod tests.
      return null;
    }
  }

  Future<UuidValue?> _tryFindUserIdByEmail(
    Session session,
    String email,
  ) async {
    try {
      final matchedProfiles = await AuthServices.instance.userProfiles.admin
          .listUserProfiles(
            session,
            email: email,
            limit: 1,
          );
      return matchedProfiles.firstOrNull?.authUserId;
    } on StateError {
      return null;
    }
  }

  UuidValue _requireAuthUserId(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw NeedloopException(
        message: 'Sign in to record and view borrow activity.',
        code: 'unauthorized',
      );
    }
    return authUserId;
  }

  String _resolveDisplayName(UserProfileModel? profile) {
    final fullName = profile?.fullName?.trim();
    if (fullName != null && fullName.isNotEmpty) {
      return fullName;
    }
    final userName = profile?.userName?.trim();
    if (userName != null && userName.isNotEmpty) {
      return userName;
    }
    final email = profile?.email?.trim();
    if (email != null && email.isNotEmpty) {
      final at = email.indexOf('@');
      return at > 0 ? email.substring(0, at) : email;
    }
    return 'Owner';
  }
}
