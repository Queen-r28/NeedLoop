import 'dart:async';

import 'package:needloop_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  const hostUserId = '550e8400-e29b-41d4-a716-446655440001';
  const guestUserId = '550e8400-e29b-41d4-a716-446655440002';

  withServerpod('Given Room and HelpRequest endpoints', (
    sessionBuilder,
    endpoints,
  ) {
    final authed = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(hostUserId, {}),
    );
    final unauthed = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.unauthenticated(),
    );

    test('when unauthenticated then room creation is rejected', () async {
      await expectLater(
        endpoints.room.createRoom(
          unauthed,
          title: 'Private Lab',
          nickname: 'Anon',
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when host creates, starts, ends, and deletes a room then lifecycle and summary are accurate',
      () async {
        final host = await endpoints.room.createRoom(
          authed,
          title: 'Hall B Hackathon',
          nickname: 'Maya',
        );

        expect(host.room.code, matches(RegExp(r'^[A-Z0-9]{6}$')));
        expect(host.room.status, RoomStatus.waiting);
        expect(host.participant.isHost, isTrue);
        expect(host.room.hostToken, isNull);
        expect(host.participant.token, isNull);
        expect(host.room.toJsonForProtocol().containsKey('hostToken'), isFalse);
        expect(
          host.participant.toJsonForProtocol().containsKey('token'),
          isFalse,
        );

        final guest = await endpoints.room.joinRoom(
          authed,
          code: ' ${host.room.code.toLowerCase()} ',
          nickname: 'Sam',
        );
        expect(guest.room.id, host.room.id);
        expect(guest.participant.isHost, isFalse);

        await expectLater(
          endpoints.room.startRoom(
            authed,
            roomId: host.room.id!,
            sessionToken: guest.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        await expectLater(
          endpoints.helpRequest.createRequest(
            authed,
            roomId: host.room.id!,
            sessionToken: guest.sessionToken,
            title: 'Need a USB-C cable',
            category: HelpRequestCategory.tech,
            urgency: HelpRequestUrgency.normal,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'room_not_live',
            ),
          ),
        );

        final liveRoom = await endpoints.room.startRoom(
          authed,
          roomId: host.room.id!,
          sessionToken: host.sessionToken,
        );
        expect(liveRoom.status, RoomStatus.live);
        expect(liveRoom.startedAt, isNotNull);

        final req1 = await endpoints.helpRequest.createRequest(
          authed,
          roomId: host.room.id!,
          sessionToken: guest.sessionToken,
          title: 'Need HDMI adapter',
          locationHint: 'Table 4',
          category: HelpRequestCategory.tech,
          urgency: HelpRequestUrgency.urgent,
        );
        expect(req1.status, HelpRequestStatus.open);
        expect(req1.authorName, 'Sam');

        await expectLater(
          endpoints.helpRequest.claimRequest(
            authed,
            requestId: req1.id!,
            sessionToken: guest.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'cannot_claim_own',
            ),
          ),
        );

        final claimed = await endpoints.helpRequest.claimRequest(
          authed,
          requestId: req1.id!,
          sessionToken: host.sessionToken,
        );
        expect(claimed.status, HelpRequestStatus.claimed);
        expect(claimed.claimedByNickname, 'Maya');

        await expectLater(
          endpoints.helpRequest.claimRequest(
            authed,
            requestId: req1.id!,
            sessionToken: guest.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'already_claimed',
            ),
          ),
        );

        final helper = await endpoints.room.joinRoom(
          authed,
          code: host.room.code,
          nickname: 'Alex',
        );
        await expectLater(
          endpoints.helpRequest.resolveRequest(
            authed,
            requestId: req1.id!,
            sessionToken: helper.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        final resolved = await endpoints.helpRequest.resolveRequest(
          authed,
          requestId: req1.id!,
          sessionToken: host.sessionToken,
        );
        expect(resolved.status, HelpRequestStatus.resolved);
        expect(resolved.resolvedAt, isNotNull);

        await endpoints.helpRequest.createRequest(
          authed,
          roomId: host.room.id!,
          sessionToken: guest.sessionToken,
          title: 'Extra extension cord',
          category: HelpRequestCategory.supply,
          urgency: HelpRequestUrgency.normal,
        );

        await expectLater(
          endpoints.room.deleteEndedRoom(
            authed,
            roomId: host.room.id!,
            sessionToken: host.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'room_not_ended',
            ),
          ),
        );

        await expectLater(
          endpoints.room.endRoom(
            authed,
            roomId: host.room.id!,
            sessionToken: guest.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        final summary = await endpoints.room.endRoom(
          authed,
          roomId: host.room.id!,
          sessionToken: host.sessionToken,
        );
        expect(summary.room.status, RoomStatus.ended);
        expect(summary.participantCount, 3);
        expect(summary.totalRequests, 2);
        expect(summary.openRequests, 1);
        expect(summary.claimedRequests, 0);
        expect(summary.resolvedRequests, 1);

        await expectLater(
          endpoints.room.startRoom(
            authed,
            roomId: host.room.id!,
            sessionToken: host.sessionToken,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'room_ended',
            ),
          ),
        );
        await expectLater(
          endpoints.room.joinRoom(
            authed,
            code: host.room.code,
            nickname: 'Latecomer',
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'room_ended',
            ),
          ),
        );
        await expectLater(
          endpoints.helpRequest.createRequest(
            authed,
            roomId: host.room.id!,
            sessionToken: host.sessionToken,
            title: 'Too late',
            category: HelpRequestCategory.other,
            urgency: HelpRequestUrgency.normal,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'room_ended',
            ),
          ),
        );

        final deleted = await endpoints.room.deleteEndedRoom(
          authed,
          roomId: host.room.id!,
          sessionToken: host.sessionToken,
        );
        expect(deleted, isTrue);
      },
    );
  });

  withServerpod('Given BorrowEndpoint with ₹5 return rule', (
    sessionBuilder,
    endpoints,
  ) {
    final owner = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(hostUserId, {}),
    );
    final friend = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        guestUserId,
        {},
      ),
    );
    final unauthed = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.unauthenticated(),
    );

    test('when unauthenticated then borrow endpoint is rejected', () async {
      await expectLater(
        endpoints.borrow.listMyActivity(unauthed),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when owner records items at ₹5 and above ₹5 then return rule and permissions are enforced',
      () async {
        // Exactly ₹5 -> no return required
        final cheapPen = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Ballpoint Pen',
          borrowerName: 'Aarav',
          costRupees: 5.0,
          returnWindowDays: 7,
          nonReturnableConfirmed: false,
        );
        expect(cheapPen.requiresReturn, isFalse);
        expect(cheapPen.status, BorrowStatus.kept);

        // Above ₹5 (₹5.01 and ₹25) -> return required
        final borderline = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Sticky Notes',
          borrowerName: 'Aarav',
          costRupees: 5.01,
          returnWindowDays: 7,
          nonReturnableConfirmed: false,
        );
        expect(borderline.requiresReturn, isTrue);
        expect(borderline.status, BorrowStatus.borrowed);

        final gelPen = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Pilot G2 Pen',
          borrowerName: 'Riya',
          costRupees: 25.0,
          notes: 'Blue ink',
          returnWindowDays: 7,
          nonReturnableConfirmed: false,
        );
        expect(gelPen.requiresReturn, isTrue);
        expect(gelPen.status, BorrowStatus.borrowed);

        // Non-owner cannot mark returned or delete
        await expectLater(
          endpoints.borrow.markReturned(friend, borrowItemId: gelPen.id!),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );
        await expectLater(
          endpoints.borrow.deleteRecord(friend, borrowItemId: gelPen.id!),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        // Owner marks returned (idempotent)
        final returned = await endpoints.borrow.markReturned(
          owner,
          borrowItemId: gelPen.id!,
        );
        expect(returned.status, BorrowStatus.returned);
        expect(returned.returnedAt, isNotNull);

        // Activity list returns all 3 items for owner, 0 for unrelated friend
        final ownerActivity = await endpoints.borrow.listMyActivity(owner);
        expect(ownerActivity, hasLength(3));
        final friendActivity = await endpoints.borrow.listMyActivity(friend);
        expect(friendActivity, isEmpty);

        // Negative cost rejected
        await expectLater(
          endpoints.borrow.recordBorrow(
            owner,
            itemName: 'Invalid Item',
            borrowerName: 'Riya',
            costRupees: -10,
            returnWindowDays: 7,
            nonReturnableConfirmed: false,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'validation_error',
            ),
          ),
        );

        // Owner deletes record
        final deleted = await endpoints.borrow.deleteRecord(
          owner,
          borrowItemId: cheapPen.id!,
        );
        expect(deleted, isTrue);

        // <= ₹5 item cannot be charged
        final cheapAgain = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Pencil',
          borrowerName: 'Kiran',
          costRupees: 5.0,
          returnWindowDays: 7,
          nonReturnableConfirmed: false,
        );
        await expectLater(
          endpoints.borrow.chargeUnreturnedItem(
            owner,
            borrowItemId: cheapAgain.id!,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'not_chargeable',
            ),
          ),
        );

        // Charging before return request + 5h grace period OR time limit fails
        await expectLater(
          endpoints.borrow.chargeUnreturnedItem(
            owner,
            borrowItemId: borderline.id!,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'payment_not_active',
            ),
          ),
        );

        // Owner requests return -> still locked during the 5-hour grace period!
        final requested = await endpoints.borrow.requestReturn(
          owner,
          borrowItemId: borderline.id!,
        );
        expect(requested.returnRequestedAt, isNotNull);
        await expectLater(
          endpoints.borrow.chargeUnreturnedItem(
            owner,
            borrowItemId: borderline.id!,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'payment_not_active',
            ),
          ),
        );

        // Non-owner cannot request return
        await expectLater(
          endpoints.borrow.requestReturn(friend, borrowItemId: borderline.id!),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        // Simulate 5h1m elapsed since return request -> payment option activates!
        final session = sessionBuilder.build();
        await BorrowItem.db.updateRow(
          session,
          requested.copyWith(
            returnRequestedAt: DateTime.now().toUtc().subtract(
              const Duration(hours: 5, minutes: 1),
            ),
          ),
        );

        final charge1 = await endpoints.borrow.chargeUnreturnedItem(
          owner,
          borrowItemId: borderline.id!,
        );
        expect(charge1.amountRupees, 5.01);
        expect(charge1.isSettled, isFalse);

        // Non-owner cannot settle or charge
        await expectLater(
          endpoints.borrow.markChargeSettled(
            friend,
            borrowItemId: borderline.id!,
          ),
          throwsA(
            isA<NeedloopException>().having((e) => e.code, 'code', 'forbidden'),
          ),
        );

        // Calling chargeUnreturnedItem twice never double-charges
        final chargeRepeat = await endpoints.borrow.chargeUnreturnedItem(
          owner,
          borrowItemId: borderline.id!,
        );
        expect(chargeRepeat.id, charge1.id);

        // Automatic overdue sweep charges exact product cost to friend's account
        final overdueItem = await BorrowItem.db.insertRow(
          session,
          BorrowItem(
            ownerUserId: UuidValue.fromString(hostUserId),
            ownerName: 'Maya',
            borrowerName: 'Dev',
            borrowerUserId: UuidValue.fromString(guestUserId),
            itemName: 'Scientific Calculator',
            costRupees: 450.0,
            requiresReturn: true,
            status: BorrowStatus.borrowed,
            borrowedAt: DateTime.now().toUtc().subtract(
              const Duration(days: 10),
            ),
            dueAt: DateTime.now().toUtc().subtract(const Duration(days: 2)),
            updatedAt: DateTime.now().toUtc(),
          ),
        );

        // Calling getAccountSummary as friend automatically sweeps overdue item
        // and appends exact ₹450 to friend's due balance!
        final friendSummary = await endpoints.borrow.getAccountSummary(friend);
        expect(friendSummary.totalDueToPayRupees, 450.0);
        expect(
          friendSummary.charges.any(
            (c) =>
                c.borrowItemId == overdueItem.id &&
                c.amountRupees == 450.0 &&
                !c.isSettled,
          ),
          isTrue,
        );

        // Owner sees ₹455.01 owed (₹5.01 + ₹450.00)
        final ownerSummaryBefore = await endpoints.borrow.getAccountSummary(
          owner,
        );
        expect(ownerSummaryBefore.totalOwedToMeRupees, 455.01);

        // Owner marks ₹450 charge paid -> friend's balance drops to ₹0!
        final settled = await endpoints.borrow.markChargeSettled(
          owner,
          borrowItemId: overdueItem.id!,
        );
        expect(settled.isSettled, isTrue);

        final friendSummaryAfter = await endpoints.borrow.getAccountSummary(
          friend,
        );
        expect(friendSummaryAfter.totalDueToPayRupees, 0.0);

        // Explicitly non-returnable item requires confirmation & approval
        await expectLater(
          endpoints.borrow.recordBorrow(
            owner,
            itemName: 'Sticker Pack',
            borrowerName: 'Kiran',
            costRupees: 40.0,
            returnWindowDays: 7,
            isReturnable: false,
            nonReturnableConfirmed: false,
          ),
          throwsA(
            isA<NeedloopException>().having(
              (e) => e.code,
              'code',
              'confirmation_required',
            ),
          ),
        );

        final approvedNonReturnable = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Sticker Pack',
          borrowerName: 'Kiran',
          costRupees: 40.0,
          returnWindowDays: 7,
          isReturnable: false,
          nonReturnableConfirmed: true,
        );
        expect(approvedNonReturnable.isReturnable, isFalse);
        expect(approvedNonReturnable.nonReturnableConfirmedAt, isNotNull);
        expect(approvedNonReturnable.dueAt, isNull);
        expect(approvedNonReturnable.status, BorrowStatus.kept);

        // Returnable item activates time limit & money request even at ₹5
        final explicitReturnable = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Clip',
          borrowerName: 'Kiran',
          costRupees: 5.0,
          returnWindowDays: 7,
          returnWindowHours: 12,
          isReturnable: true,
          nonReturnableConfirmed: false,
        );
        expect(explicitReturnable.isReturnable, isTrue);
        expect(explicitReturnable.dueAt, isNotNull);
        expect(explicitReturnable.status, BorrowStatus.borrowed);
      },
    );
  });

  withServerpod(
    'Given live watchRoom stream',
    (sessionBuilder, endpoints) {
      test(
        'when participant watches room then receives snapshot and live events',
        () async {
          final hostSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              hostUserId,
              {},
            ),
          );
          final guestSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              guestUserId,
              {},
            ),
          );
          final watcherSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              hostUserId,
              {},
            ),
          );

          final host = await endpoints.room.createRoom(
            hostSession,
            title: 'Design Crit',
            nickname: 'Priya',
          );

          final events = <RoomEvent>[];
          final firstEvent = Completer<void>();
          final done = Completer<void>();
          final stream = endpoints.room.watchRoom(
            watcherSession,
            roomId: host.room.id!,
            sessionToken: host.sessionToken,
          );
          final sub = stream.listen(
            (event) {
              events.add(event);
              if (!firstEvent.isCompleted) firstEvent.complete();
              if (events.length == 3 && !done.isCompleted) done.complete();
            },
            onError: (Object e, StackTrace st) {
              if (!firstEvent.isCompleted) firstEvent.completeError(e, st);
              if (!done.isCompleted) done.completeError(e, st);
            },
          );

          await firstEvent.future.timeout(const Duration(seconds: 5));

          await endpoints.room.joinRoom(
            guestSession,
            code: host.room.code,
            nickname: 'Devon',
          );
          await endpoints.room.startRoom(
            hostSession,
            roomId: host.room.id!,
            sessionToken: host.sessionToken,
          );

          try {
            await done.future.timeout(const Duration(seconds: 5));
          } finally {
            await sub.cancel();
          }
          expect(events.first.type, RoomEventType.snapshot);
          expect(events.first.snapshot?.participants, hasLength(1));
          expect(
            events.map((e) => e.type),
            [
              RoomEventType.snapshot,
              RoomEventType.participantJoined,
              RoomEventType.roomUpdated,
            ],
          );
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
