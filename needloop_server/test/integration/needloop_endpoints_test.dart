import 'dart:async';

import 'package:needloop_server/src/generated/protocol.dart';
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
        );
        expect(cheapPen.requiresReturn, isFalse);
        expect(cheapPen.status, BorrowStatus.kept);

        // Above ₹5 (₹5.01 and ₹25) -> return required
        final borderline = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Sticky Notes',
          borrowerName: 'Aarav',
          costRupees: 5.01,
        );
        expect(borderline.requiresReturn, isTrue);
        expect(borderline.status, BorrowStatus.borrowed);

        final gelPen = await endpoints.borrow.recordBorrow(
          owner,
          itemName: 'Pilot G2 Pen',
          borrowerName: 'Riya',
          costRupees: 25.0,
          notes: 'Blue ink',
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
