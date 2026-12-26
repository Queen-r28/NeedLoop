// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../../core/room_error.dart';
import '../../core/theme.dart';
import '../../providers/auth_providers.dart';
import '../../providers/borrow_providers.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/help_request_card.dart';
import '../../widgets/record_borrow_sheet.dart';

enum _BorrowFilter { all, mustReturn, returned, noReturn }

/// Saved Borrow & Return Activity ledger where owners log borrowed items,
/// enter costs in ₹, and track mandatory returns for items above ₹5.
class BorrowLedgerScreen extends ConsumerStatefulWidget {
  const BorrowLedgerScreen({super.key, this.onBack, this.roomId});

  final VoidCallback? onBack;
  final int? roomId;

  @override
  ConsumerState<BorrowLedgerScreen> createState() => _BorrowLedgerScreenState();
}

class _BorrowLedgerScreenState extends ConsumerState<BorrowLedgerScreen> {
  _BorrowFilter _filter = _BorrowFilter.all;

  Future<void> _recordItem() async {
    final created = await showRecordBorrowModal(
      context,
      roomId: widget.roomId,
    );
    if (created == null || !mounted) return;
    final msg = created.requiresReturn
        ? 'Saved! ${created.borrowerName} must return ${created.itemName} (${formatRupees(created.costRupees)}).'
        : 'Saved! ${created.itemName} (${formatRupees(created.costRupees)}) needs no return.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: created.requiresReturn
            ? NeedloopColors.signal
            : NeedloopColors.live,
        content: Text(msg),
      ),
    );
  }

  Future<void> _markReturned(BorrowItem item) async {
    final id = item.id;
    if (id == null) return;
    final error = await ref
        .read(borrowActionProvider.notifier)
        .markReturned(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.live,
        content: Text(
          error ?? '${item.itemName} marked returned — activity saved.',
        ),
      ),
    );
  }

  Future<void> _deleteRecord(BorrowItem item) async {
    final id = item.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SignalCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Delete borrow record?',
                  style: Theme.of(dialogContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Remove "${item.itemName}" (${formatRupees(item.costRupees)}) from your saved activity?',
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    color: NeedloopColors.ink,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SignalButton(
                        label: 'Cancel',
                        backgroundColor: NeedloopColors.surface,
                        foregroundColor: NeedloopColors.ink,
                        compact: true,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SignalButton(
                        label: 'Delete',
                        icon: Icons.delete_outline_rounded,
                        backgroundColor: NeedloopColors.error,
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
    if (confirmed != true || !mounted) return;
    final error = await ref
        .read(borrowActionProvider.notifier)
        .deleteRecord(id);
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

  List<BorrowItem> _applyFilter(List<BorrowItem> items) {
    return switch (_filter) {
      _BorrowFilter.all => items,
      _BorrowFilter.mustReturn =>
        items.where((i) => i.status == BorrowStatus.borrowed).toList(),
      _BorrowFilter.returned =>
        items.where((i) => i.status == BorrowStatus.returned).toList(),
      _BorrowFilter.noReturn =>
        items.where((i) => i.status == BorrowStatus.kept).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final activityState = ref.watch(borrowActivityProvider);
    final currentUserId = ref.watch(authUserIdProvider);
    final pendingId = ref.watch(pendingBorrowItemIdProvider);

    final allItems = activityState.valueOrNull ?? const <BorrowItem>[];
    final mustReturnItems = allItems
        .where((i) => i.status == BorrowStatus.borrowed)
        .toList();
    final returnedCount = allItems
        .where((i) => i.status == BorrowStatus.returned)
        .length;
    final noReturnCount = allItems
        .where((i) => i.status == BorrowStatus.kept)
        .length;
    final pendingValue = mustReturnItems.fold<double>(
      0,
      (sum, item) => sum + item.costRupees,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= NeedloopBreakpoints.tablet;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: NeedloopColors.ink,
              ),
              onPressed: () {
                if (widget.onBack != null) {
                  widget.onBack!();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            ),
            title: Row(
              children: [
                const NeedloopBeaconMark(size: 28),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text(
                    'Borrow & Return Activity',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: NeedloopColors.ink,
                ),
                onPressed: () => ref.invalidate(borrowActivityProvider),
              ),
              if (isTablet)
                Padding(
                  padding: const EdgeInsets.only(right: 14, left: 4),
                  child: IntrinsicWidth(
                    child: SignalButton(
                      label: 'Record item',
                      icon: Icons.add_rounded,
                      backgroundColor: NeedloopColors.signal,
                      compact: true,
                      onPressed: _recordItem,
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: !isTablet
              ? FloatingActionButton.extended(
                  onPressed: _recordItem,
                  backgroundColor: NeedloopColors.signal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: NeedloopColors.ink, width: 2),
                  ),
                  elevation: 0,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Record item',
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
                    maxWidth: isTablet ? 980 : 620,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isTablet ? 28 : 20,
                      8,
                      isTablet ? 28 : 20,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SummaryStrip(
                          pendingCount: mustReturnItems.length,
                          pendingValue: pendingValue,
                          returnedCount: returnedCount,
                          noReturnCount: noReturnCount,
                          isWide: isTablet,
                        ),
                        const SizedBox(height: 14),
                        _BorrowFilterBar(
                          selected: _filter,
                          allCount: allItems.length,
                          mustReturnCount: mustReturnItems.length,
                          returnedCount: returnedCount,
                          noReturnCount: noReturnCount,
                          onChanged: (f) => setState(() => _filter = f),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: activityState.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(
                                color: NeedloopColors.signal,
                              ),
                            ),
                            error: (error, _) => Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 420,
                                ),
                                child: SignalErrorBanner(
                                  message: formatNeedloopError(error),
                                  onRetry: () =>
                                      ref.invalidate(borrowActivityProvider),
                                ),
                              ),
                            ),
                            data: (items) {
                              final filtered = _applyFilter(items);
                              if (filtered.isEmpty) {
                                return _EmptyBorrowView(
                                  isFiltered: items.isNotEmpty,
                                  onRecord: _recordItem,
                                  onClearFilter: () => setState(
                                    () => _filter = _BorrowFilter.all,
                                  ),
                                );
                              }
                              return ListView.separated(
                                padding: const EdgeInsets.only(bottom: 96),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) {
                                  final item = filtered[index];
                                  return _BorrowItemCard(
                                    item: item,
                                    isOwner:
                                        currentUserId != null &&
                                        item.ownerUserId == currentUserId,
                                    isBusy: pendingId == item.id,
                                    onMarkReturned: () => _markReturned(item),
                                    onDelete: () => _deleteRecord(item),
                                  );
                                },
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

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.pendingCount,
    required this.pendingValue,
    required this.returnedCount,
    required this.noReturnCount,
    required this.isWide,
  });

  final int pendingCount;
  final double pendingValue;
  final int returnedCount;
  final int noReturnCount;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _MiniMetric(
        label: 'Must return (> ₹5)',
        value: '$pendingCount',
        bg: NeedloopColors.signalSoft,
      ),
      _MiniMetric(
        label: 'Value pending',
        value: formatRupees(pendingValue),
        bg: NeedloopColors.waitingSoft,
      ),
      _MiniMetric(
        label: 'Returned',
        value: '$returnedCount',
        bg: NeedloopColors.liveSoft,
      ),
      _MiniMetric(
        label: 'Under ₹5 (keep)',
        value: '$noReturnCount',
        bg: NeedloopColors.surfaceMuted,
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: tiles[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: 10),
            Expanded(child: tiles[1]),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: tiles[2]),
            const SizedBox(width: 10),
            Expanded(child: tiles[3]),
          ],
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.bg,
  });

  final String label;
  final String value;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeedloopColors.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: tabularStyle(
              Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: NeedloopColors.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowFilterBar extends StatelessWidget {
  const _BorrowFilterBar({
    required this.selected,
    required this.allCount,
    required this.mustReturnCount,
    required this.returnedCount,
    required this.noReturnCount,
    required this.onChanged,
  });

  final _BorrowFilter selected;
  final int allCount;
  final int mustReturnCount;
  final int returnedCount;
  final int noReturnCount;
  final ValueChanged<_BorrowFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _BorrowFilterChip(
            label: 'All',
            count: allCount,
            selected: selected == _BorrowFilter.all,
            color: NeedloopColors.ink,
            onTap: () => onChanged(_BorrowFilter.all),
          ),
          const SizedBox(width: 8),
          _BorrowFilterChip(
            label: 'Must return (> ₹5)',
            count: mustReturnCount,
            selected: selected == _BorrowFilter.mustReturn,
            color: NeedloopColors.signal,
            onTap: () => onChanged(_BorrowFilter.mustReturn),
          ),
          const SizedBox(width: 8),
          _BorrowFilterChip(
            label: 'Returned',
            count: returnedCount,
            selected: selected == _BorrowFilter.returned,
            color: NeedloopColors.live,
            onTap: () => onChanged(_BorrowFilter.returned),
          ),
          const SizedBox(width: 8),
          _BorrowFilterChip(
            label: '≤ ₹5 (no return)',
            count: noReturnCount,
            selected: selected == _BorrowFilter.noReturn,
            color: NeedloopColors.ended,
            onTap: () => onChanged(_BorrowFilter.noReturn),
          ),
        ],
      ),
    );
  }
}

class _BorrowFilterChip extends StatelessWidget {
  const _BorrowFilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? color : NeedloopColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NeedloopColors.ink, width: 1.5),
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

class _BorrowItemCard extends StatelessWidget {
  const _BorrowItemCard({
    required this.item,
    required this.isOwner,
    required this.isBusy,
    required this.onMarkReturned,
    required this.onDelete,
  });

  final BorrowItem item;
  final bool isOwner;
  final bool isBusy;
  final VoidCallback onMarkReturned;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final (railColor, badgeBg, badgeFg, badgeLabel) = switch (item.status) {
      BorrowStatus.borrowed => (
        NeedloopColors.signal,
        NeedloopColors.signalSoft,
        NeedloopColors.signal,
        'MUST RETURN',
      ),
      BorrowStatus.returned => (
        NeedloopColors.live,
        NeedloopColors.liveSoft,
        NeedloopColors.live,
        'RETURNED',
      ),
      BorrowStatus.kept => (
        NeedloopColors.ended,
        NeedloopColors.endedSoft,
        NeedloopColors.ended,
        'NO RETURN (≤ ₹5)',
      ),
    };

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: item.status == BorrowStatus.returned
            ? NeedloopColors.surfaceMuted.withValues(alpha: 0.65)
            : NeedloopColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NeedloopColors.ink, width: 1.8),
        boxShadow: const [
          BoxShadow(color: NeedloopColors.ink, offset: Offset(3, 3)),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: railColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: badgeFg, width: 1.2),
                          ),
                          child: Text(
                            badgeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: badgeFg,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: NeedloopColors.canvas,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: NeedloopColors.ink,
                              width: 1.3,
                            ),
                          ),
                          child: Text(
                            formatRupees(item.costRupees),
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: NeedloopColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.itemName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17.5,
                        decoration: item.status == BorrowStatus.returned
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isOwner
                              ? 'You → ${item.borrowerName}'
                              : '${item.ownerName} → You',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: NeedloopColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                        ),
                        Text(
                          formatRelativeTime(item.borrowedAt),
                          style: tabularStyle(
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.notes != null && item.notes!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.notes!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                    if (isOwner) ...[
                      const SizedBox(height: 12),
                      const TicketDivider(color: Color(0x3312161E)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (item.status == BorrowStatus.borrowed)
                            Expanded(
                              child: SignalButton(
                                label: 'Mark returned',
                                icon: Icons.assignment_turned_in_outlined,
                                backgroundColor: NeedloopColors.live,
                                compact: true,
                                isLoading: isBusy,
                                onPressed: onMarkReturned,
                              ),
                            )
                          else if (item.status == BorrowStatus.returned)
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: NeedloopColors.live,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      item.returnedAt != null
                                          ? 'Returned ${formatRelativeTime(item.returnedAt!)}'
                                          : 'Returned',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: NeedloopColors.live,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Expanded(
                              child: Text(
                                'Cost is ₹5 or under — return optional.',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(fontSize: 12),
                              ),
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Delete record',
                            onPressed: isBusy ? null : onDelete,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                            ),
                            color: NeedloopColors.inkMuted,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBorrowView extends StatelessWidget {
  const _EmptyBorrowView({
    required this.isFiltered,
    required this.onRecord,
    required this.onClearFilter,
  });

  final bool isFiltered;
  final VoidCallback onRecord;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SignalCard(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const NeedloopBeaconMark(
                  size: 52,
                  backgroundColor: NeedloopColors.signalSoft,
                ),
                const SizedBox(height: 14),
                Text(
                  isFiltered
                      ? 'No records match this filter'
                      : 'No borrow records yet',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  isFiltered
                      ? 'Switch back to All to view your complete activity.'
                      : 'Lent a pen, charger, or book? Enter its cost — anything above ₹5 is automatically flagged for return.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                SignalButton(
                  label: isFiltered ? 'Show all records' : 'Record first item',
                  icon: isFiltered ? null : Icons.add_rounded,
                  backgroundColor: isFiltered
                      ? NeedloopColors.ink
                      : NeedloopColors.signal,
                  onPressed: isFiltered ? onClearFilter : onRecord,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
