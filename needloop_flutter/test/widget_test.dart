// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:needloop/core/theme.dart';
import 'package:needloop/features/home/home_screen.dart';
import 'package:needloop/features/summary/session_ended_screen.dart';
import 'package:needloop/providers/auth_providers.dart';
import 'package:needloop/providers/borrow_providers.dart';
import 'package:needloop/providers/help_request_providers.dart';
import 'package:needloop/providers/room_providers.dart';
import 'package:needloop/widgets/help_request_card.dart';
import 'package:needloop/widgets/record_borrow_sheet.dart';
import 'package:needloop_client/needloop_client.dart';

void main() {
  test(
    'sortHelpRequests orders open urgent first, then claimed, then resolved',
    () {
      final base = DateTime.utc(2026, 12, 26, 10, 0);
      HelpRequest make({
        required int id,
        required HelpRequestStatus status,
        HelpRequestUrgency urgency = HelpRequestUrgency.normal,
        int minutes = 0,
      }) {
        return HelpRequest(
          id: id,
          roomId: 1,
          authorId: 1,
          authorName: 'Maya',
          title: 'Req $id',
          category: HelpRequestCategory.tech,
          urgency: urgency,
          status: status,
          createdAt: base.add(Duration(minutes: minutes)),
          updatedAt: base.add(Duration(minutes: minutes)),
        );
      }

      final sorted = sortHelpRequests([
        make(
          id: 1,
          status: HelpRequestStatus.resolved,
          urgency: HelpRequestUrgency.urgent,
          minutes: 10,
        ),
        make(id: 2, status: HelpRequestStatus.open, minutes: 1),
        make(id: 3, status: HelpRequestStatus.claimed, minutes: 5),
        make(
          id: 4,
          status: HelpRequestStatus.open,
          urgency: HelpRequestUrgency.urgent,
          minutes: 2,
        ),
        make(id: 5, status: HelpRequestStatus.open, minutes: 6),
      ]);

      expect(sorted.map((r) => r.id).toList(), [4, 5, 2, 3, 1]);
    },
  );

  test('formatRupees formats whole and decimal amounts cleanly', () {
    expect(formatRupees(5), '₹5');
    expect(formatRupees(25.0), '₹25');
    expect(formatRupees(5.5), '₹5.50');
  });

  testWidgets(
    'HomeScreen validates empty nickname and switches to Create mode on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(420, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isAuthenticatedProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            theme: buildNeedloopTheme(),
            home: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('needloop'), findsOneWidget);
      expect(find.text('LIVE ROOM BOARD'), findsOneWidget);

      await tester.tap(find.text('Join room').last);
      await tester.pump();
      expect(
        find.text('Pick a quick nickname so people know who you are.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).first, 'Maya');
      await tester.pump();
      expect(
        find.text('Pick a quick nickname so people know who you are.'),
        findsNothing,
      );

      await tester.tap(find.text('Create room'));
      await tester.pumpAndSettle();
      expect(find.text('Room or event name'), findsOneWidget);
    },
  );

  testWidgets(
    'HomeScreen renders desktop split hero with showcase cards without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 840);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isAuthenticatedProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            theme: buildNeedloopTheme(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Need a 65W laptop charger'), findsOneWidget);
      expect(find.text('HDMI-to-USB-C adapter for demo'), findsOneWidget);
      expect(find.text('Extra whiteboard markers'), findsOneWidget);
    },
  );

  testWidgets('RecordBorrowSheet previews the ₹5 return rule live', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildNeedloopTheme(),
          home: const Scaffold(body: RecordBorrowSheet(isDialog: true)),
        ),
      ),
    );

    final costField = find.byType(TextField).at(2);
    await tester.enterText(costField, '5');
    await tester.pump();
    expect(find.textContaining('Non-returnable'), findsWidgets);
    expect(find.text('Confirm & approve non-returnable'), findsOneWidget);

    await tester.enterText(costField, '20');
    await tester.pump();
    expect(find.textContaining('Return required'), findsOneWidget);
    expect(
      find.textContaining('activates only 5 hours after you request return'),
      findsOneWidget,
    );
    expect(find.text('5 hours'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
  });

  testWidgets(
    'HelpRequestCard renders claimed cobalt state and host open controls cleanly',
    (tester) async {
      final now = DateTime.now().toUtc();
      final claimedReq = HelpRequest(
        id: 1,
        roomId: 10,
        authorId: 2,
        authorName: 'Sam',
        title: 'Need an HDMI cable at the main projector',
        locationHint: 'Stage left',
        category: HelpRequestCategory.tech,
        urgency: HelpRequestUrgency.urgent,
        status: HelpRequestStatus.claimed,
        claimedByParticipantId: 3,
        claimedByNickname: 'Priya',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNeedloopTheme(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: HelpRequestCard(
                request: claimedReq,
                currentParticipantId: 1,
                isHost: true,
                roomIsLive: true,
                pendingAction: RequestActionKind.resolve,
                onResolve: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('CLAIMED'), findsOneWidget);
      expect(find.text('URGENT'), findsOneWidget);
      expect(find.text('Claimed by Priya'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets(
    'SessionEndedScreen renders wrap-up progress ring and unresolved breakdown',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final room = Room(
        id: 9,
        code: 'HACK7K',
        title: 'Hall B Hackathon',
        status: RoomStatus.ended,
        createdAt: DateTime.utc(2026, 12, 26, 9),
        endedAt: DateTime.utc(2026, 12, 26, 12),
      );
      final host = Participant(
        id: 1,
        roomId: 9,
        nickname: 'Maya',
        isHost: true,
        joinedAt: DateTime.utc(2026, 12, 26, 9),
      );
      final summary = RoomSummary(
        room: room,
        participantCount: 18,
        totalRequests: 10,
        openRequests: 2,
        claimedRequests: 1,
        resolvedRequests: 7,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeSessionProvider.overrideWith(
              () => _SeededSessionNotifier(
                JoinResult(room: room, participant: host, sessionToken: 'tok'),
              ),
            ),
            endedRoomSummaryProvider.overrideWith(
              () => _SeededSummaryNotifier(summary),
            ),
            roomLiveStateProvider.overrideWith(
              (ref) => Stream.value(
                RoomSnapshot(
                  room: room,
                  participants: [host],
                  helpRequests: const [],
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: buildNeedloopTheme(),
            home: const SessionEndedScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('70%'), findsOneWidget);
      expect(find.text('2 open · 1 claimed'), findsOneWidget);
      expect(find.text('Clear room data & exit'), findsOneWidget);
    },
  );
}

class _SeededSessionNotifier extends ActiveSessionNotifier {
  _SeededSessionNotifier(this._initial);
  final JoinResult _initial;
  @override
  JoinResult? build() => _initial;
}

class _SeededSummaryNotifier extends EndedRoomSummaryNotifier {
  _SeededSummaryNotifier(this._initial);
  final RoomSummary _initial;
  @override
  RoomSummary? build() => _initial;
}
