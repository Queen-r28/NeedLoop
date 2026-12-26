// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../../core/theme.dart';
import '../../providers/room_providers.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/status_pill.dart';

/// Confirmation dialog shown before the host ends an active room.
Future<bool> confirmEndRoomDialog(
  BuildContext context,
  String roomTitle,
) async {
  return _showConfirmPassDialog(
    context,
    icon: Icons.stop_circle_outlined,
    iconColor: NeedloopColors.error,
    title: 'End this room?',
    body:
        'Ending "$roomTitle" closes the board for everyone right away. '
        'No new requests, claims, or joins will be accepted.',
    cancelLabel: 'Cancel',
    confirmLabel: 'End room',
    confirmIcon: Icons.stop_rounded,
    confirmColor: NeedloopColors.error,
  );
}

/// Confirmation dialog shown before leaving an active room.
Future<bool> confirmLeaveRoomDialog(
  BuildContext context, {
  required bool isHost,
}) async {
  return _showConfirmPassDialog(
    context,
    icon: Icons.logout_rounded,
    iconColor: NeedloopColors.ink,
    title: 'Leave this room?',
    body: isHost
        ? 'Leaving disconnects you from this session and you will not be able to return as host.'
        : 'You can rejoin later with the room code while the session is still open.',
    cancelLabel: 'Stay',
    confirmLabel: 'Leave',
    confirmIcon: Icons.logout_rounded,
    confirmColor: NeedloopColors.ink,
  );
}

/// Confirmation dialog shown before permanently deleting an ended room.
Future<bool> confirmClearRoomDialog(
  BuildContext context,
  String roomTitle,
) async {
  return _showConfirmPassDialog(
    context,
    icon: Icons.delete_sweep_outlined,
    iconColor: NeedloopColors.error,
    title: 'Clear room data?',
    body:
        'This permanently deletes "$roomTitle", its participants, and '
        'all help requests from the server.',
    cancelLabel: 'Cancel',
    confirmLabel: 'Delete',
    confirmIcon: Icons.delete_outline_rounded,
    confirmColor: NeedloopColors.error,
  );
}

Future<bool> _showConfirmPassDialog(
  BuildContext context, {
  required IconData icon,
  required Color iconColor,
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  required IconData confirmIcon,
  required Color confirmColor,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SignalCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, size: 25, color: iconColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(dialogContext).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                body,
                style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                  color: NeedloopColors.ink,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SignalButton(
                      label: cancelLabel,
                      backgroundColor: NeedloopColors.surface,
                      foregroundColor: NeedloopColors.ink,
                      compact: true,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SignalButton(
                      label: confirmLabel,
                      icon: confirmIcon,
                      backgroundColor: confirmColor,
                      compact: true,
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return confirmed == true;
}

/// Clean Session Wrap-up Pass shown to every participant immediately when the
/// host ends the room.
class SessionEndedScreen extends ConsumerWidget {
  const SessionEndedScreen({super.key});

  Future<void> _clearAndExit(
    BuildContext context,
    WidgetRef ref,
    String roomTitle,
  ) async {
    final confirmed = await confirmClearRoomDialog(context, roomTitle);
    if (!confirmed || !context.mounted) return;
    final error = await ref
        .read(roomActionProvider.notifier)
        .deleteEndedRoomAndExit();
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: NeedloopColors.error,
          content: Text(error),
        ),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room data cleared from the server.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSession = ref.watch(activeSessionProvider);
    if (activeSession == null) return const SizedBox.shrink();

    final liveSnapshot = ref.watch(roomLiveStateProvider).valueOrNull;
    final storedSummary = ref.watch(endedRoomSummaryProvider);
    final actionState = ref.watch(roomActionProvider);

    final summary =
        storedSummary ??
        (liveSnapshot != null
            ? summaryFromSnapshot(liveSnapshot)
            : RoomSummary(
                room: activeSession.room,
                participantCount: 1,
                totalRequests: 0,
                openRequests: 0,
                claimedRequests: 0,
                resolvedRequests: 0,
              ));

    final isHost = activeSession.participant.isHost;
    final isLoading = actionState.isLoading;
    final unresolvedCount = summary.openRequests + summary.claimedRequests;

    return Scaffold(
      body: SignalBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= NeedloopBreakpoints.tablet;

              final statTiles = [
                _StatTile(
                  label: 'Participants',
                  value: '${summary.participantCount}',
                  icon: Icons.groups_2_outlined,
                  color: NeedloopColors.canvas,
                ),
                _StatTile(
                  label: 'Total posted',
                  value: '${summary.totalRequests}',
                  icon: Icons.campaign_outlined,
                  color: NeedloopColors.waitingSoft,
                ),
                _StatTile(
                  label: 'Resolved',
                  value: '${summary.resolvedRequests}',
                  icon: Icons.verified_outlined,
                  color: NeedloopColors.liveSoft,
                ),
                _StatTile(
                  label: 'Unresolved',
                  value: '$unresolvedCount',
                  sublabel: unresolvedCount > 0
                      ? '${summary.openRequests} open · ${summary.claimedRequests} claimed'
                      : null,
                  icon: Icons.hourglass_bottom_rounded,
                  color: NeedloopColors.claimedSoft,
                ),
              ];

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 32 : 20,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 700 : 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const NeedloopWordmark(),
                            const StatusPill(status: RoomStatus.ended),
                          ],
                        ),
                        const SizedBox(height: 22),
                        SignalCard(
                          padding: EdgeInsets.all(isWide ? 28 : 22),
                          shadowOffset: const Offset(5, 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'SESSION WRAP-UP',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                fontSize: 10.5,
                                                letterSpacing: 1.25,
                                                color: NeedloopColors.ended,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          summary.room.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                fontSize: isWide ? 28 : 24,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'This room is now closed. No new requests, claims, or joins are accepted.',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ResolutionProgressRing(
                                    resolved: summary.resolvedRequests,
                                    total: summary.totalRequests,
                                    size: isWide ? 112 : 92,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              const TicketDivider(),
                              const SizedBox(height: 20),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < statTiles.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const SizedBox(width: 12),
                                      Expanded(child: statTiles[i]),
                                    ],
                                  ],
                                )
                              else ...[
                                Row(
                                  children: [
                                    Expanded(child: statTiles[0]),
                                    const SizedBox(width: 12),
                                    Expanded(child: statTiles[1]),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: statTiles[2]),
                                    const SizedBox(width: 12),
                                    Expanded(child: statTiles[3]),
                                  ],
                                ),
                              ],
                              if (actionState.hasError) ...[
                                const SizedBox(height: 16),
                                SignalErrorBanner(
                                  message: actionState.error.toString(),
                                ),
                              ],
                              const SizedBox(height: 22),
                              if (isWide && isHost)
                                Row(
                                  children: [
                                    Expanded(
                                      child: SignalButton(
                                        label: 'Clear room data & exit',
                                        icon: Icons.delete_sweep_outlined,
                                        backgroundColor: NeedloopColors.surface,
                                        foregroundColor: NeedloopColors.error,
                                        isLoading: isLoading,
                                        onPressed: () => _clearAndExit(
                                          context,
                                          ref,
                                          summary.room.title,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: SignalButton(
                                        label: 'Return to Home',
                                        icon: Icons.home_outlined,
                                        backgroundColor: NeedloopColors.ink,
                                        onPressed: isLoading
                                            ? null
                                            : () => ref
                                                  .read(
                                                    roomActionProvider.notifier,
                                                  )
                                                  .leaveRoom(),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                SignalButton(
                                  label: 'Return to Home',
                                  icon: Icons.home_outlined,
                                  backgroundColor: NeedloopColors.ink,
                                  onPressed: isLoading
                                      ? null
                                      : () => ref
                                            .read(roomActionProvider.notifier)
                                            .leaveRoom(),
                                ),
                                if (isHost) ...[
                                  const SizedBox(height: 12),
                                  SignalButton(
                                    label: 'Clear room data & exit',
                                    icon: Icons.delete_sweep_outlined,
                                    backgroundColor: NeedloopColors.surface,
                                    foregroundColor: NeedloopColors.error,
                                    isLoading: isLoading,
                                    onPressed: () => _clearAndExit(
                                      context,
                                      ref,
                                      summary.room.title,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.sublabel,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? sublabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeedloopColors.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: NeedloopColors.ink),
          const SizedBox(height: 8),
          Text(
            value,
            style: tabularStyle(
              Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 28,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: NeedloopColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
          if (sublabel != null) ...[
            const SizedBox(height: 2),
            Text(
              sublabel!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
