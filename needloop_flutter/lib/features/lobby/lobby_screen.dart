// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../../core/room_error.dart';
import '../../core/theme.dart';
import '../../providers/room_providers.dart';
import '../../widgets/room_code_badge.dart';
import '../../widgets/status_pill.dart';
import '../summary/session_ended_screen.dart';

/// Live room lobby displaying a shareable stage pass (inline QR on desktop),
/// real-time participant roster, and host Go Live / End Room controls.
class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSession = ref.watch(activeSessionProvider);
    if (activeSession == null) {
      return const SizedBox.shrink();
    }

    final liveState = ref.watch(roomLiveStateProvider);
    final actionState = ref.watch(roomActionProvider);

    final snapshot = liveState.valueOrNull;
    final room = snapshot?.room ?? activeSession.room;
    final participants = snapshot?.participants ?? [activeSession.participant];
    final isHost = activeSession.participant.isHost;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Leave room',
          icon: const Icon(Icons.arrow_back_rounded, color: NeedloopColors.ink),
          onPressed: () async {
            final confirmed = await confirmLeaveRoomDialog(
              context,
              isHost: isHost,
            );
            if (!confirmed || !context.mounted) return;
            ref.read(roomActionProvider.notifier).leaveRoom();
          },
        ),
        title: Text(
          room.title,
          style: Theme.of(context).textTheme.titleLarge,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: StatusPill(status: room.status),
          ),
        ],
      ),
      body: SignalBackdrop(
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide =
                  constraints.maxWidth >= NeedloopBreakpoints.desktop;

              final codePass = RoomCodeBadge(
                key: const ValueKey('waiting-code'),
                code: room.code,
                roomTitle: room.title,
                showInlineQr: isWide,
              );

              final rosterAndActions = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ParticipantRosterCard(
                    participants: participants,
                    myParticipantId: activeSession.participant.id,
                  ),
                  if (actionState.hasError) ...[
                    const SizedBox(height: 14),
                    SignalErrorBanner(message: actionState.error.toString()),
                  ],
                  const SizedBox(height: 20),
                  _LobbyControls(
                    room: room,
                    isHost: isHost,
                    isLoading: actionState.isLoading,
                  ),
                ],
              );

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 36 : 20,
                    8,
                    isWide ? 36 : 20,
                    28,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 1020 : 540),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ConnectionBanner(
                          liveState: liveState,
                          onRetry: () => ref.invalidate(roomLiveStateProvider),
                        ),
                        const SizedBox(height: 16),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: codePass),
                              const SizedBox(width: 28),
                              Expanded(flex: 6, child: rosterAndActions),
                            ],
                          )
                        else ...[
                          codePass,
                          const SizedBox(height: 20),
                          rosterAndActions,
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ParticipantRosterCard extends StatelessWidget {
  const _ParticipantRosterCard({
    required this.participants,
    required this.myParticipantId,
  });

  final List<Participant> participants;
  final int? myParticipantId;

  @override
  Widget build(BuildContext context) {
    return SignalCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_2_outlined,
                size: 20,
                color: NeedloopColors.ink,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'In the room',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: NeedloopColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${participants.length}',
                  style: tabularStyle(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: NeedloopColors.surface,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Everyone listed below will switch to the live help board the moment the host starts.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          const TicketDivider(),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final person in participants)
                _ParticipantChip(
                  participant: person,
                  isMe: person.id == myParticipantId,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LobbyControls extends ConsumerWidget {
  const _LobbyControls({
    required this.room,
    required this.isHost,
    required this.isLoading,
  });

  final Room room;
  final bool isHost;
  final bool isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isHost) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SignalButton(
            label: 'Go live for everyone',
            icon: Icons.rocket_launch_rounded,
            backgroundColor: NeedloopColors.live,
            isLoading: isLoading,
            onPressed: () => ref.read(roomActionProvider.notifier).startRoom(),
          ),
          const SizedBox(height: 10),
          SignalButton(
            label: 'End room',
            icon: Icons.stop_circle_outlined,
            backgroundColor: NeedloopColors.surface,
            foregroundColor: NeedloopColors.error,
            onPressed: isLoading
                ? null
                : () async {
                    final confirmed = await confirmEndRoomDialog(
                      context,
                      room.title,
                    );
                    if (!confirmed || !context.mounted) return;
                    final error = await ref
                        .read(roomActionProvider.notifier)
                        .endRoom();
                    if (error != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: NeedloopColors.error,
                          content: Text(error),
                        ),
                      );
                    }
                  },
          ),
        ],
      );
    }

    return SignalCard(
      color: NeedloopColors.waitingSoft,
      shadowOffset: const Offset(3, 3),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.3,
              color: NeedloopColors.waiting,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You're in the lobby",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Waiting for the host to open the live help board...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: NeedloopColors.ink.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner({required this.liveState, required this.onRetry});

  final AsyncValue<RoomSnapshot> liveState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (liveState.isLoading && !liveState.hasValue) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: NeedloopColors.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: NeedloopColors.ink.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: NeedloopColors.ink,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Syncing room state...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: NeedloopColors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (liveState.hasError) {
      return SignalErrorBanner(
        message: formatNeedloopError(liveState.error!),
        onRetry: onRetry,
      );
    }

    return Row(
      children: [
        const Icon(Icons.sensors_rounded, size: 16, color: NeedloopColors.live),
        const SizedBox(width: 6),
        Text(
          'Live updates connected',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: NeedloopColors.ink,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

class _ParticipantChip extends StatelessWidget {
  const _ParticipantChip({required this.participant, required this.isMe});

  final Participant participant;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final initial = participant.nickname.isNotEmpty
        ? participant.nickname[0].toUpperCase()
        : '?';
    final avatarColor = participant.isHost
        ? NeedloopColors.signal
        : NeedloopColors.avatarFor(participant.nickname);

    return Container(
      padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
      decoration: BoxDecoration(
        color: isMe ? NeedloopColors.signalSoft : NeedloopColors.canvas,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: NeedloopColors.ink,
          width: isMe ? 1.8 : 1.4,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: avatarColor,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              isMe ? '${participant.nickname} (you)' : participant.nickname,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: NeedloopColors.ink,
                fontSize: 13.5,
              ),
            ),
          ),
          if (participant.isHost) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: NeedloopColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'HOST',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
