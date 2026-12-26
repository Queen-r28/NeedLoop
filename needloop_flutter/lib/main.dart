// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import 'client.dart';
import 'core/theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/board/live_board_screen.dart';
import 'features/home/home_screen.dart';
import 'features/lobby/lobby_screen.dart';
import 'features/summary/session_ended_screen.dart';
import 'providers/auth_providers.dart';
import 'providers/room_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const ProviderScope(child: NeedloopApp()));
}

class NeedloopApp extends ConsumerWidget {
  const NeedloopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final activeSession = ref.watch(activeSessionProvider);

    return MaterialApp(
      title: 'needloop',
      debugShowCheckedModeBanner: false,
      theme: buildNeedloopTheme(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: !isAuthenticated
            ? const NeedloopAuthScreen(key: ValueKey('auth-screen'))
            : activeSession == null
            ? const HomeScreen(key: ValueKey('home-screen'))
            : const _ActiveRoomRouter(key: ValueKey('active-room-router')),
      ),
    );
  }
}

/// Keeps the unified room WebSocket subscription alive across `waiting` -> `live`
/// transitions so the screen switches instantaneously without reconnecting.
class _ActiveRoomRouter extends ConsumerWidget {
  const _ActiveRoomRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSession = ref.watch(activeSessionProvider);
    final liveState = ref.watch(roomLiveStateProvider);
    final room = liveState.valueOrNull?.room ?? activeSession?.room;

    if (room == null) {
      return const HomeScreen();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: switch (room.status) {
        RoomStatus.waiting => const LobbyScreen(key: ValueKey('lobby-screen')),
        RoomStatus.live => const LiveBoardScreen(
          key: ValueKey('live-board-screen'),
        ),
        RoomStatus.ended => const SessionEndedScreen(
          key: ValueKey('session-ended-screen'),
        ),
      },
    );
  }
}
