import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../services/room_auth.dart';

/// Tracks items lent between friends with cost-based return rules.
///
/// Requires authentication so all borrow/return activity is securely tied to
/// user accounts and persisted in PostgreSQL. Items costing strictly above
/// ₹5 (`costRupees > 5`) are flagged as requiring return.
class BorrowEndpoint extends Endpoint {
  static const double returnThresholdRupees = 5.0;
  static const double _maxCostRupees = 1000000.0;
  static const int _maxItemNameLength = 80;
  static const int _maxBorrowerNameLength = 40;
  static const int _maxNotesLength = 160;
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  bool get requireLogin => true;

  /// Records a borrowed item for the signed-in owner and enforces the ₹5 rule.
  Future<BorrowItem> recordBorrow(
    Session session, {
    required String itemName,
    required String borrowerName,
    String? borrowerEmail,
    required double costRupees,
    String? notes,
    int? roomId,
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

    final requiresReturn = normalizedCost > returnThresholdRupees;
    final status = requiresReturn ? BorrowStatus.borrowed : BorrowStatus.kept;
    final now = DateTime.now().toUtc();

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
        requiresReturn: requiresReturn,
        status: status,
        notes: cleanNotes,
        roomId: roomId,
        borrowedAt: now,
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
      return BorrowItem.db.updateRow(
        session,
        item.copyWith(
          status: BorrowStatus.returned,
          returnedAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );
    });
  }

  /// Lists all borrow activity involving the signed-in user (as owner or friend).
  Future<List<BorrowItem>> listMyActivity(Session session) async {
    final callerUserId = _requireAuthUserId(session);
    final profile = await _tryLoadUserProfile(session);
    final callerEmail = profile?.email?.trim().toLowerCase();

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

  /// Deletes a borrow record owned by the signed-in user.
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
