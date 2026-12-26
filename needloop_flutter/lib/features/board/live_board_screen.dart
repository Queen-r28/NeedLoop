import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../../core/room_error.dart';
import '../../core/theme.dart';
import '../../providers/help_request_providers.dart';
import '../../providers/room_providers.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/help_request_card.dart';
import '../../widgets/post_request_sheet.dart';
import '../../widgets/record_borrow_sheet.dart';
import '../../widgets/room_code_badge.dart';
import '../../widgets/status_pill.dart';
import '../borrow/borrow_ledger_screen.dart';
import '../summary/session_ended_screen.dart';

enum _BoardFilter { all, urgent, open, claimed, resolved }

enum _BoardLayout { lanes, list }

/// Responsive Live Help Board:
/// - Mobile: focused single-column feed + floating Post button
/// - Tablet: 2-column grid + compact KPI bar
/// - Desktop: 3-lane live Kanban board (Open | Claimed | Resolved) with a
///   Lanes / List switcher
class LiveBoardScreen extends ConsumerStatefulWidget {
  const LiveBoardScreen({super.key});

  @override
  ConsumerState<LiveBoardScreen> createState() => _LiveBoardScreenState();
}

class _LiveBoardScreenState extends ConsumerState<LiveBoardScreen> {
  _BoardFilter _filter = _BoardFilter.all;
  _BoardLayout _layout = _BoardLayout.lanes;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _openPostSheet() async {
    final posted = await showPostRequestModal(context);
    if (posted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Help request broadcast to the room!')),
      );
    }
  }

  Future<void> _claim(HelpRequest request) async {
    final requestId = request.id;
    if (requestId == null) return;
    final error = await ref
        .read(helpRequestActionProvider.notifier)
        .claimRequest(requestId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.claimed,
        content: Text(error ?? "You're on it! Everyone sees it claimed."),
      ),
    );
  }

  Future<void> _resolve(HelpRequest request) async {
    final requestId = request.id;
    if (requestId == null) return;
    final error = await ref
        .read(helpRequestActionProvider.notifier)
        .resolveRequest(requestId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.live,
        content: Text(
          error ?? 'Marked resolved — board updated for everyone.',
        ),
      ),
    );
  }

  Future<void> _endRoom(Room room) async {
    final confirmed = await confirmEndRoomDialog(context, room.title);
    if (!confirmed || !mounted) return;
    final error = await ref.read(roomActionProvider.notifier).endRoom();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: NeedloopColors.error,
          content: Text(error),
        ),
      );
    }
  }

  List<HelpRequest> _applyFilter(List<HelpRequest> items) {
    return switch (_filter) {
      _BoardFilter.all => items,
      _BoardFilter.urgent =>
        items
            .where(
              (r) =>
                  r.urgency == HelpRequestUrgency.urgent &&
                  r.status != HelpRequestStatus.resolved,
            )
            .toList(),
      _BoardFilter.open =>
        items.where((r) => r.status == HelpRequestStatus.open).toList(),
      _BoardFilter.claimed =>
        items.where((r) => r.status == HelpRequestStatus.claimed).toList(),
      _BoardFilter.resolved =>
        items.where((r) => r.status == HelpRequestStatus.resolved).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final activeSession = ref.watch(activeSessionProvider);
    if (activeSession == null) return const SizedBox.shrink();

    final roomLiveState = ref.watch(roomLiveStateProvider);
    final roomActionState = ref.watch(roomActionProvider);
    final pendingAction = ref.watch(pendingRequestActionProvider);

    final snapshot = roomLiveState.valueOrNull;
    final room = snapshot?.room ?? activeSession.room;
    final participants = snapshot?.participants ?? [activeSession.participant];
    final canPost = room.status == RoomStatus.live;
    final isHost = activeSession.participant.isHost;
    final allLoaded = snapshot?.helpRequests ?? const <HelpRequest>[];

    final urgentCount = allLoaded
        .where(
          (r) =>
              r.urgency == HelpRequestUrgency.urgent &&
              r.status != HelpRequestStatus.resolved,
        )
        .length;
    final openItems = allLoaded
        .where((r) => r.status == HelpRequestStatus.open)
        .toList();
    final claimedItems = allLoaded
        .where((r) => r.status == HelpRequestStatus.claimed)
        .toList();
    final resolvedItems = allLoaded
        .where((r) => r.status == HelpRequestStatus.resolved)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isTablet = width >= NeedloopBreakpoints.tablet;
        final isWideBoard = width >= NeedloopBreakpoints.wideBoard;

        final showLanes =
            isWideBoard &&
            _layout == _BoardLayout.lanes &&
            _filter == _BoardFilter.all &&
            allLoaded.isNotEmpty;

        Widget buildCard(HelpRequest item) {
          final itemPending = pendingAction?.requestId == item.id
              ? pendingAction?.kind
              : null;
          return HelpRequestCard(
            key: ValueKey('req-${item.id}'),
            request: item,
            currentParticipantId: activeSession.participant.id,
            isHost: isHost,
            roomIsLive: canPost,
            pendingAction: itemPending,
            onClaim: () => _claim(item),
            onResolve: () => _resolve(item),
          );
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Leave room',
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: NeedloopColors.ink,
              ),
              onPressed: () async {
                final confirmed = await confirmLeaveRoomDialog(
                  context,
                  isHost: isHost,
                );
                if (!confirmed || !context.mounted) return;
                ref.read(roomActionProvider.notifier).leaveRoom();
              },
            ),
            title: Row(
              children: [
                const NeedloopBeaconMark(size: 28),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    room.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (canPost && isTablet)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IntrinsicWidth(
                    child: SignalButton(
                      label: 'Lend item',
                      icon: Icons.currency_rupee_rounded,
                      backgroundColor: NeedloopColors.surface,
                      foregroundColor: NeedloopColors.ink,
                      compact: true,
                      onPressed: () async {
                        final created = await showRecordBorrowModal(
                          context,
                          roomId: room.id,
                        );
                        if (created != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: created.requiresReturn
                                  ? NeedloopColors.signal
                                  : NeedloopColors.live,
                              content: Text(
                                created.requiresReturn
                                    ? 'Saved! ${created.borrowerName} must return ${created.itemName}.'
                                    : 'Saved! No return required (≤ ₹5).',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
              if (canPost && isTablet)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IntrinsicWidth(
                    child: SignalButton(
                      label: 'Post need',
                      icon: Icons.add_rounded,
                      backgroundColor: NeedloopColors.signal,
                      compact: true,
                      onPressed: _openPostSheet,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Borrow & Return Activity',
                icon: const Icon(
                  Icons.receipt_long_outlined,
                  color: NeedloopColors.ink,
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BorrowLedgerScreen(roomId: room.id),
                  ),
                ),
              ),
              if (isHost && room.status != RoomStatus.ended)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: IntrinsicWidth(
                    child: SignalButton(
                      label: 'End room',
                      icon: Icons.stop_circle_outlined,
                      backgroundColor: NeedloopColors.errorSoft,
                      foregroundColor: NeedloopColors.error,
                      compact: true,
                      isLoading: roomActionState.isLoading,
                      onPressed: () => _endRoom(room),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: canPost && !isTablet
              ? FloatingActionButton.extended(
                  onPressed: _openPostSheet,
                  backgroundColor: NeedloopColors.signal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: NeedloopColors.ink, width: 2),
                  ),
                  elevation: 0,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Post need',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                )
              : null,
          body: SignalBackdrop(
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWideBoard ? 1320 : (isTablet ? 940 : 680),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isWideBoard ? 28 : 20,
                      6,
                      isWideBoard ? 28 : 20,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BoardHeaderStrip(
                          code: room.code,
                          roomTitle: room.title,
                          roomStatus: room.status,
                          participantCount: participants.length,
                          liveState: roomLiveState,
                          onRetry: () => ref.invalidate(roomLiveStateProvider),
                          layout: _layout,
                          showLayoutToggle: isWideBoard && allLoaded.isNotEmpty,
                          onLayoutChanged: (value) => setState(() {
                            _layout = value;
                            if (value == _BoardLayout.lanes) {
                              _filter = _BoardFilter.all;
                            }
                          }),
                        ),
                        const SizedBox(height: 14),
                        _FilterBar(
                          selected: _filter,
                          allCount: allLoaded.length,
                          urgentCount: urgentCount,
                          openCount: openItems.length,
                          claimedCount: claimedItems.length,
                          resolvedCount: resolvedItems.length,
                          onChanged: (filter) =>
                              setState(() => _filter = filter),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (roomLiveState.isLoading && snapshot == null) {
                                return const _BoardLoadingView();
                              }
                              if (roomLiveState.hasError && snapshot == null) {
                                return _BoardErrorView(
                                  message: formatNeedloopError(
                                    roomLiveState.error!,
                                  ),
                                  onRetry: () =>
                                      ref.invalidate(roomLiveStateProvider),
                                );
                              }
                              final filtered = _applyFilter(allLoaded);
                              if (filtered.isEmpty) {
                                return _BoardEmptyView(
                                  isFiltered: allLoaded.isNotEmpty,
                                  canPost: canPost,
                                  onPost: _openPostSheet,
                                  onClearFilter: () => setState(
                                    () => _filter = _BoardFilter.all,
                                  ),
                                );
                              }

                              if (showLanes) {
                                return _KanbanBoardView(
                                  openItems: openItems,
                                  claimedItems: claimedItems,
                                  resolvedItems: resolvedItems,
                                  cardBuilder: buildCard,
                                );
                              }

                              if (isTablet) {
                                final columns =
                                    width >= NeedloopBreakpoints.wideBoard
                                    ? 3
                                    : 2;
                                return _ResponsiveCardGrid(
                                  items: filtered,
                                  columns: columns,
                                  cardBuilder: buildCard,
                                );
                              }

                              return ListView.separated(
                                padding: const EdgeInsets.only(bottom: 96),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) =>
                                    buildCard(filtered[index]),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KanbanBoardView extends StatelessWidget {
  const _KanbanBoardView({
    required this.openItems,
    required this.claimedItems,
    required this.resolvedItems,
    required this.cardBuilder,
  });

  final List<HelpRequest> openItems;
  final List<HelpRequest> claimedItems;
  final List<HelpRequest> resolvedItems;
  final Widget Function(HelpRequest item) cardBuilder;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _KanbanLane(
            title: 'Open',
            subtitle: 'Waiting for someone nearby',
            count: openItems.length,
            accentColor: NeedloopColors.waiting,
            softColor: NeedloopColors.waitingSoft,
            items: openItems,
            emptyMessage: 'No open requests right now.',
            cardBuilder: cardBuilder,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _KanbanLane(
            title: 'Claimed',
            subtitle: 'Helpers on the way',
            count: claimedItems.length,
            accentColor: NeedloopColors.claimed,
            softColor: NeedloopColors.claimedSoft,
            items: claimedItems,
            emptyMessage: 'Nothing claimed yet.',
            cardBuilder: cardBuilder,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _KanbanLane(
            title: 'Resolved',
            subtitle: 'Completed this session',
            count: resolvedItems.length,
            accentColor: NeedloopColors.live,
            softColor: NeedloopColors.liveSoft,
            items: resolvedItems,
            emptyMessage: 'Completed items land here.',
            cardBuilder: cardBuilder,
          ),
        ),
      ],
    );
  }
}

class _KanbanLane extends StatelessWidget {
  const _KanbanLane({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.accentColor,
    required this.softColor,
    required this.items,
    required this.emptyMessage,
    required this.cardBuilder,
  });

  final String title;
  final String subtitle;
  final int count;
  final Color accentColor;
  final Color softColor;
  final List<HelpRequest> items;
  final String emptyMessage;
  final Widget Function(HelpRequest item) cardBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: NeedloopColors.surfaceMuted.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: NeedloopColors.ink.withValues(alpha: 0.16),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              border: Border(
                bottom: BorderSide(
                  color: NeedloopColors.ink.withValues(alpha: 0.18),
                  width: 1.4,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: NeedloopColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: NeedloopColors.ink, width: 1.3),
                  ),
                  child: Text(
                    '$count',
                    style: tabularStyle(
                      const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: NeedloopColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        emptyMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) => cardBuilder(items[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({
    required this.items,
    required this.columns,
    required this.cardBuilder,
  });

  final List<HelpRequest> items;
  final int columns;
  final Widget Function(HelpRequest item) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final buckets = List.generate(columns, (_) => <HelpRequest>[]);
    for (var i = 0; i < items.length; i++) {
      buckets[i % columns].add(items[i]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = 0; c < columns; c++) ...[
            if (c > 0) const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < buckets[c].length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    cardBuilder(buckets[c][i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoardHeaderStrip extends StatelessWidget {
  const _BoardHeaderStrip({
    required this.code,
    required this.roomTitle,
    required this.roomStatus,
    required this.participantCount,
    required this.liveState,
    required this.onRetry,
    required this.layout,
    required this.showLayoutToggle,
    required this.onLayoutChanged,
  });

  final String code;
  final String roomTitle;
  final RoomStatus roomStatus;
  final int participantCount;
  final AsyncValue<RoomSnapshot> liveState;
  final VoidCallback onRetry;
  final _BoardLayout layout;
  final bool showLayoutToggle;
  final ValueChanged<_BoardLayout> onLayoutChanged;

  @override
  Widget build(BuildContext context) {
    final (syncLabel, syncColor, syncIcon) = liveState.hasError
        ? ('Offline', NeedloopColors.error, Icons.wifi_off_rounded)
        : liveState.isLoading && !liveState.hasValue
        ? ('Syncing...', NeedloopColors.waiting, Icons.sync_rounded)
        : ('Live', NeedloopColors.live, Icons.sensors_rounded);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            RoomCodeBadge(code: code, roomTitle: roomTitle, compact: true),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(status: roomStatus),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: NeedloopColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: NeedloopColors.ink, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.groups_2_outlined,
                        size: 15,
                        color: NeedloopColors.ink,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$participantCount here',
                        style: tabularStyle(
                          const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: NeedloopColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showLayoutToggle)
                  _LayoutToggle(layout: layout, onChanged: onLayoutChanged),
                if (liveState.hasError || !liveState.hasValue)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: liveState.hasError
                          ? NeedloopColors.errorSoft
                          : NeedloopColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: liveState.hasError
                            ? NeedloopColors.error
                            : NeedloopColors.ink,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(syncIcon, size: 14, color: syncColor),
                        const SizedBox(width: 4),
                        Text(
                          syncLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: liveState.hasError
                                ? NeedloopColors.error
                                : NeedloopColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (liveState.hasError && liveState.hasValue) ...[
          const SizedBox(height: 10),
          SignalErrorBanner(
            message: 'Live sync interrupted. Showing last update.',
            onRetry: onRetry,
          ),
        ],
      ],
    );
  }
}

class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.layout, required this.onChanged});

  final _BoardLayout layout;
  final ValueChanged<_BoardLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: NeedloopColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NeedloopColors.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LayoutOption(
            icon: Icons.view_column_outlined,
            tooltip: 'Board lanes',
            selected: layout == _BoardLayout.lanes,
            onTap: () => onChanged(_BoardLayout.lanes),
          ),
          _LayoutOption(
            icon: Icons.grid_view_rounded,
            tooltip: 'Grid view',
            selected: layout == _BoardLayout.list,
            onTap: () => onChanged(_BoardLayout.list),
          ),
        ],
      ),
    );
  }
}

class _LayoutOption extends StatelessWidget {
  const _LayoutOption({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? NeedloopColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(
              icon,
              size: 16,
              color: selected ? NeedloopColors.surface : NeedloopColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.allCount,
    required this.urgentCount,
    required this.openCount,
    required this.claimedCount,
    required this.resolvedCount,
    required this.onChanged,
  });

  final _BoardFilter selected;
  final int allCount;
  final int urgentCount;
  final int openCount;
  final int claimedCount;
  final int resolvedCount;
  final ValueChanged<_BoardFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            count: allCount,
            selected: selected == _BoardFilter.all,
            onTap: () => onChanged(_BoardFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Urgent',
            count: urgentCount,
            selected: selected == _BoardFilter.urgent,
            accentColor: NeedloopColors.signal,
            onTap: () => onChanged(_BoardFilter.urgent),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Open',
            count: openCount,
            selected: selected == _BoardFilter.open,
            accentColor: NeedloopColors.waiting,
            onTap: () => onChanged(_BoardFilter.open),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Claimed',
            count: claimedCount,
            selected: selected == _BoardFilter.claimed,
            accentColor: NeedloopColors.claimed,
            onTap: () => onChanged(_BoardFilter.claimed),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Resolved',
            count: resolvedCount,
            selected: selected == _BoardFilter.resolved,
            accentColor: NeedloopColors.live,
            onTap: () => onChanged(_BoardFilter.resolved),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.accentColor = NeedloopColors.ink,
  });

  final String label;
  final int count;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? accentColor : NeedloopColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NeedloopColors.ink, width: 1.5),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: NeedloopColors.ink,
                      offset: Offset(1.5, 1.5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : NeedloopColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.24)
                      : NeedloopColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: tabularStyle(
                    TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : NeedloopColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoardLoadingView extends StatelessWidget {
  const _BoardLoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: NeedloopColors.signal),
          const SizedBox(height: 12),
          Text(
            'Connecting to live help board...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardErrorView extends StatelessWidget {
  const _BoardErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SignalCard(
          color: NeedloopColors.errorSoft,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 34,
                color: NeedloopColors.error,
              ),
              const SizedBox(height: 10),
              Text(
                'Could not load requests',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: NeedloopColors.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SignalButton(
                label: 'Retry sync',
                icon: Icons.refresh_rounded,
                backgroundColor: NeedloopColors.ink,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoardEmptyView extends StatelessWidget {
  const _BoardEmptyView({
    required this.isFiltered,
    required this.canPost,
    required this.onPost,
    required this.onClearFilter,
  });

  final bool isFiltered;
  final bool canPost;
  final VoidCallback onPost;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 72),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SignalCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const NeedloopBeaconMark(
                  size: 56,
                  backgroundColor: NeedloopColors.signalSoft,
                  accentColor: NeedloopColors.signal,
                ),
                const SizedBox(height: 16),
                Text(
                  isFiltered
                      ? 'No requests match this filter'
                      : 'All quiet in this room',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  isFiltered
                      ? 'Switch back to All to see every active and resolved request.'
                      : 'Need a charger, a quick answer, or an extra hand? Broadcast it live to everyone here.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (isFiltered)
                  SignalButton(
                    label: 'Show all requests',
                    backgroundColor: NeedloopColors.ink,
                    onPressed: onClearFilter,
                  )
                else if (canPost)
                  SignalButton(
                    label: 'Post the first need',
                    icon: Icons.add_rounded,
                    backgroundColor: NeedloopColors.signal,
                    onPressed: onPost,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
