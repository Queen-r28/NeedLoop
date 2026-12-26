import 'dart:async';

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

enum _LedgerTab { items, charges }

enum _BorrowFilter { all, mustReturn, charged, returned, noReturn }

/// Saved Borrow & Return Activity ledger where owners log borrowed items,
/// enter exact costs in ₹, and unreturned `> ₹5` items are automatically
/// charged (exact product cost, never random) to the friend's account balance.
class BorrowLedgerScreen extends ConsumerStatefulWidget {
  const BorrowLedgerScreen({super.key, this.onBack, this.roomId});

  final VoidCallback? onBack;
  final int? roomId;

  @override
  ConsumerState<BorrowLedgerScreen> createState() => _BorrowLedgerScreenState();
}

class _BorrowLedgerScreenState extends ConsumerState<BorrowLedgerScreen> {
  _LedgerTab _tab = _LedgerTab.items;
  _BorrowFilter _filter = _BorrowFilter.all;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _requestReturn(BorrowItem item) async {
    final id = item.id;
    if (id == null) return;
    final error = await ref
        .read(borrowActionProvider.notifier)
        .requestReturn(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.claimed,
        content: Text(
          error ??
              'Return requested from ${item.borrowerName}. Payment activates after 5 hours if not returned.',
        ),
      ),
    );
  }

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
          error ?? '${item.itemName} marked returned — balance updated.',
        ),
      ),
    );
  }

  Future<void> _chargeUnreturned(BorrowItem item) async {
    final id = item.id;
    if (id == null) return;
    final exactCost = formatRupees(item.costRupees);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SignalCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 24,
                      color: NeedloopColors.signal,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Charge exact product cost?',
                        style: Theme.of(dialogContext).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${item.borrowerName} cannot return "${item.itemName}". '
                  'The exact cost of $exactCost will be automatically added to their account due balance.',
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
                        label: 'Charge $exactCost',
                        icon: Icons.currency_rupee_rounded,
                        backgroundColor: NeedloopColors.signal,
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
        .chargeUnreturnedItem(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.claimed,
        content: Text(
          error ??
              '$exactCost automatically added to ${item.borrowerName}\'s account.',
        ),
      ),
    );
  }

  Future<void> _markSettled(int borrowItemId, String label) async {
    final error = await ref
        .read(borrowActionProvider.notifier)
        .markChargeSettled(borrowItemId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error != null
            ? NeedloopColors.error
            : NeedloopColors.live,
        content: Text(error ?? '$label marked paid and settled.'),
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
                  'Remove "${item.itemName}" (${formatRupees(item.costRupees)}) and any linked account charge?',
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
      _BorrowFilter.charged =>
        items.where((i) => i.status == BorrowStatus.charged).toList(),
      _BorrowFilter.returned =>
        items.where((i) => i.status == BorrowStatus.returned).toList(),
      _BorrowFilter.noReturn =>
        items.where((i) => i.status == BorrowStatus.kept).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final activityState = ref.watch(borrowActivityProvider);
    final summaryState = ref.watch(accountSummaryProvider);
    final currentUserId = ref.watch(authUserIdProvider);
    final pendingId = ref.watch(pendingBorrowItemIdProvider);

    final allItems = activityState.valueOrNull ?? const <BorrowItem>[];
    final summary = summaryState.valueOrNull;
    final mustReturnCount = allItems
        .where((i) => i.status == BorrowStatus.borrowed)
        .length;
    final chargedCount = allItems
        .where((i) => i.status == BorrowStatus.charged)
        .length;
    final returnedCount = allItems
        .where((i) => i.status == BorrowStatus.returned)
        .length;
    final noReturnCount = allItems
        .where((i) => i.status == BorrowStatus.kept)
        .length;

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
            title: const Row(
              children: [
                NeedloopBeaconMark(size: 28),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Borrow & Account Ledger',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh & check overdue charges',
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: NeedloopColors.ink,
                ),
                onPressed: () {
                  ref.invalidate(borrowActivityProvider);
                  ref.invalidate(accountSummaryProvider);
                },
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
                        _AccountBalanceBanner(
                          summary: summary,
                          isWide: isTablet,
                        ),
                        const SizedBox(height: 14),
                        _LedgerTabSwitch(
                          selected: _tab,
                          itemCount: allItems.length,
                          chargeCount: summary?.charges.length ?? 0,
                          onChanged: (tab) => setState(() => _tab = tab),
                        ),
                        const SizedBox(height: 12),
                        if (_tab == _LedgerTab.items) ...[
                          _BorrowFilterBar(
                            selected: _filter,
                            allCount: allItems.length,
                            mustReturnCount: mustReturnCount,
                            chargedCount: chargedCount,
                            returnedCount: returnedCount,
                            noReturnCount: noReturnCount,
                            onChanged: (f) => setState(() => _filter = f),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Expanded(
                          child: _tab == _LedgerTab.charges
                              ? _ChargesListView(
                                  summaryState: summaryState,
                                  currentUserId: currentUserId,
                                  pendingBorrowItemId: pendingId,
                                  onMarkPaid: (charge) => _markSettled(
                                    charge.borrowItemId,
                                    charge.itemName,
                                  ),
                                )
                              : activityState.when(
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
                                        onRetry: () {
                                          ref.invalidate(
                                            borrowActivityProvider,
                                          );
                                          ref.invalidate(
                                            accountSummaryProvider,
                                          );
                                        },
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
                                      padding: const EdgeInsets.only(
                                        bottom: 96,
                                      ),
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
                                          onMarkReturned: () =>
                                              _markReturned(item),
                                          onRequestReturn: () =>
                                              _requestReturn(item),
                                          onChargeUnreturned: () =>
                                              _chargeUnreturned(item),
                                          onMarkPaid: () {
                                            final id = item.id;
                                            if (id != null) {
                                              _markSettled(id, item.itemName);
                                            }
                                          },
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

class _AccountBalanceBanner extends StatelessWidget {
  const _AccountBalanceBanner({
    required this.summary,
    required this.isWide,
  });

  final AccountSummary? summary;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final dueToPay = summary?.totalDueToPayRupees ?? 0;
    final owedToMe = summary?.totalOwedToMeRupees ?? 0;
    final pendingCount = summary?.pendingReturnCount ?? 0;

    final cards = [
      _BalanceTile(
        label: 'Due on your account',
        value: formatRupees(dueToPay),
        icon: Icons.account_balance_wallet_outlined,
        bg: dueToPay > 0 ? NeedloopColors.signalSoft : NeedloopColors.surface,
        accent: dueToPay > 0 ? NeedloopColors.signal : NeedloopColors.ink,
      ),
      _BalanceTile(
        label: 'Owed to you',
        value: formatRupees(owedToMe),
        icon: Icons.savings_outlined,
        bg: owedToMe > 0 ? NeedloopColors.claimedSoft : NeedloopColors.surface,
        accent: owedToMe > 0 ? NeedloopColors.claimed : NeedloopColors.ink,
      ),
      _BalanceTile(
        label: 'Pending returns (> ₹5)',
        value: '$pendingCount',
        icon: Icons.assignment_return_outlined,
        bg: NeedloopColors.waitingSoft,
        accent: NeedloopColors.waiting,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWide)
          Row(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: cards[i]),
              ],
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 10),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 10),
          cards[2],
        ],
        const SizedBox(height: 6),
        Text(
          'Exact product cost is automatically appended as an in-app account balance when a > ₹5 item is unreturned (no bank auto-debit).',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.bg,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color bg;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeedloopColors.ink, width: 1.6),
        boxShadow: const [
          BoxShadow(color: NeedloopColors.ink, offset: Offset(2, 2)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: tabularStyle(
                    Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 21,
                      height: 1.05,
                    ),
                  ),
                ),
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
          ),
        ],
      ),
    );
  }
}

class _LedgerTabSwitch extends StatelessWidget {
  const _LedgerTabSwitch({
    required this.selected,
    required this.itemCount,
    required this.chargeCount,
    required this.onChanged,
  });

  final _LedgerTab selected;
  final int itemCount;
  final int chargeCount;
  final ValueChanged<_LedgerTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NeedloopColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeedloopColors.ink, width: 1.6),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabPill(
              label: 'Borrowed items ($itemCount)',
              selected: selected == _LedgerTab.items,
              onTap: () => onChanged(_LedgerTab.items),
            ),
          ),
          Expanded(
            child: _TabPill(
              label: 'Account charges ($chargeCount)',
              selected: selected == _LedgerTab.charges,
              onTap: () => onChanged(_LedgerTab.charges),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? NeedloopColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(color: NeedloopColors.ink, width: 1.4)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tabularStyle(
              Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 12.5,
                color: selected ? NeedloopColors.ink : NeedloopColors.inkMuted,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BorrowFilterBar extends StatelessWidget {
  const _BorrowFilterBar({
    required this.selected,
    required this.allCount,
    required this.mustReturnCount,
    required this.chargedCount,
    required this.returnedCount,
    required this.noReturnCount,
    required this.onChanged,
  });

  final _BorrowFilter selected;
  final int allCount;
  final int mustReturnCount;
  final int chargedCount;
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
            color: NeedloopColors.waiting,
            onTap: () => onChanged(_BorrowFilter.mustReturn),
          ),
          const SizedBox(width: 8),
          _BorrowFilterChip(
            label: 'Charged',
            count: chargedCount,
            selected: selected == _BorrowFilter.charged,
            color: NeedloopColors.signal,
            onTap: () => onChanged(_BorrowFilter.charged),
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
            label: 'Non-returnable',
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
    required this.onRequestReturn,
    required this.onChargeUnreturned,
    required this.onMarkPaid,
    required this.onDelete,
  });

  final BorrowItem item;
  final bool isOwner;
  final bool isBusy;
  final VoidCallback onMarkReturned;
  final VoidCallback onRequestReturn;
  final VoidCallback onChargeUnreturned;
  final VoidCallback onMarkPaid;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isSettled = item.settledAt != null;
    final (railColor, badgeBg, badgeFg, badgeLabel) = switch (item.status) {
      BorrowStatus.borrowed => (
        NeedloopColors.waiting,
        NeedloopColors.waitingSoft,
        NeedloopColors.waiting,
        'MUST RETURN',
      ),
      BorrowStatus.charged =>
        isSettled
            ? (
                NeedloopColors.live,
                NeedloopColors.liveSoft,
                NeedloopColors.live,
                'CHARGED · PAID',
              )
            : (
                NeedloopColors.signal,
                NeedloopColors.signalSoft,
                NeedloopColors.signal,
                'CHARGED TO ACCOUNT',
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
        'NON-RETURNABLE',
      ),
    };

    final dueLabel = item.status == BorrowStatus.borrowed
        ? formatDueLabel(item.dueAt)
        : '';
    final paymentReady = isPaymentActive(item);
    final activatesAt = paymentActivatesAt(item);
    final remainingUntilPayment = activatesAt?.difference(
      DateTime.now().toUtc(),
    );
    final hasRequestedReturn = item.returnRequestedAt != null;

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
                              letterSpacing: 0.55,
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
                        if (dueLabel.isNotEmpty)
                          Text(
                            '· $dueLabel',
                            style: tabularStyle(
                              const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: NeedloopColors.waiting,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (item.status == BorrowStatus.borrowed) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: paymentReady
                              ? NeedloopColors.signalSoft
                              : hasRequestedReturn
                              ? NeedloopColors.claimedSoft
                              : NeedloopColors.canvas,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: paymentReady
                                ? NeedloopColors.signal
                                : hasRequestedReturn
                                ? NeedloopColors.claimed
                                : NeedloopColors.borderSubtle,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              paymentReady
                                  ? Icons.lock_open_rounded
                                  : hasRequestedReturn
                                  ? Icons.timer_outlined
                                  : Icons.lock_clock_outlined,
                              size: 16,
                              color: paymentReady
                                  ? NeedloopColors.signal
                                  : hasRequestedReturn
                                  ? NeedloopColors.claimed
                                  : NeedloopColors.inkMuted,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                paymentReady
                                    ? 'Payment option active — exact cost ${formatRupees(item.costRupees)} can now be charged.'
                                    : hasRequestedReturn
                                    ? (isOwner
                                          ? 'Return requested · payment activates in ${formatDurationCompact(remainingUntilPayment ?? Duration.zero)}'
                                          : 'Owner requested return · return within ${formatDurationCompact(remainingUntilPayment ?? Duration.zero)} to avoid ${formatRupees(item.costRupees)} charge')
                                    : 'Payment locked until 5h after return request or time limit passes.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 12,
                                      color: NeedloopColors.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (item.status == BorrowStatus.charged) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSettled
                              ? NeedloopColors.liveSoft
                              : NeedloopColors.signalSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isSettled
                              ? 'Exact cost ${formatRupees(item.chargedAmountRupees ?? item.costRupees)} settled.'
                              : isOwner
                              ? 'Exact cost ${formatRupees(item.chargedAmountRupees ?? item.costRupees)} added to ${item.borrowerName}\'s account.'
                              : 'Exact cost ${formatRupees(item.chargedAmountRupees ?? item.costRupees)} added to your account balance.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 12,
                                color: NeedloopColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (item.status == BorrowStatus.borrowed) ...[
                            IntrinsicWidth(
                              child: SignalButton(
                                label: 'Mark returned',
                                icon: Icons.assignment_turned_in_outlined,
                                backgroundColor: NeedloopColors.live,
                                compact: true,
                                isLoading: isBusy,
                                onPressed: onMarkReturned,
                              ),
                            ),
                            if (!hasRequestedReturn && !paymentReady)
                              IntrinsicWidth(
                                child: SignalButton(
                                  label: 'Request return (5h)',
                                  icon: Icons.notifications_active_outlined,
                                  backgroundColor: NeedloopColors.claimed,
                                  compact: true,
                                  onPressed: isBusy ? null : onRequestReturn,
                                ),
                              ),
                            if (paymentReady)
                              IntrinsicWidth(
                                child: SignalButton(
                                  label: "Can't return · Charge",
                                  icon: Icons.currency_rupee_rounded,
                                  backgroundColor: NeedloopColors.signalSoft,
                                  foregroundColor: NeedloopColors.signal,
                                  compact: true,
                                  onPressed: isBusy ? null : onChargeUnreturned,
                                ),
                              ),
                          ] else if (item.status == BorrowStatus.charged &&
                              !isSettled) ...[
                            IntrinsicWidth(
                              child: SignalButton(
                                label: 'Mark paid',
                                icon: Icons.verified_outlined,
                                backgroundColor: NeedloopColors.claimed,
                                compact: true,
                                isLoading: isBusy,
                                onPressed: onMarkPaid,
                              ),
                            ),
                            IntrinsicWidth(
                              child: SignalButton(
                                label: 'Returned instead',
                                icon: Icons.undo_rounded,
                                backgroundColor: NeedloopColors.surface,
                                foregroundColor: NeedloopColors.ink,
                                compact: true,
                                onPressed: isBusy ? null : onMarkReturned,
                              ),
                            ),
                          ] else if (item.status == BorrowStatus.returned)
                            Text(
                              item.returnedAt != null
                                  ? 'Returned ${formatRelativeTime(item.returnedAt!)}'
                                  : 'Returned',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: NeedloopColors.live,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                            )
                          else
                            Text(
                              item.status == BorrowStatus.kept
                                  ? 'Non-returnable approved — no time limit or payment.'
                                  : 'Charge settled.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(fontSize: 12),
                            ),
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

class _ChargesListView extends StatelessWidget {
  const _ChargesListView({
    required this.summaryState,
    required this.currentUserId,
    required this.pendingBorrowItemId,
    required this.onMarkPaid,
  });

  final AsyncValue<AccountSummary?> summaryState;
  final UuidValue? currentUserId;
  final int? pendingBorrowItemId;
  final ValueChanged<UserAccountCharge> onMarkPaid;

  @override
  Widget build(BuildContext context) {
    return summaryState.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: NeedloopColors.signal),
      ),
      error: (error, _) => Center(
        child: SignalErrorBanner(message: formatNeedloopError(error)),
      ),
      data: (summary) {
        final charges = summary?.charges ?? const <UserAccountCharge>[];
        if (charges.isEmpty) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SignalCard(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const NeedloopBeaconMark(
                      size: 50,
                      backgroundColor: NeedloopColors.liveSoft,
                      accentColor: NeedloopColors.live,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'No account charges',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'When an item costing above ₹5 is unreturned, its exact cost appears automatically here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: charges.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, index) {
            final charge = charges[index];
            final isOwner =
                currentUserId != null && charge.ownerUserId == currentUserId;
            return SignalCard(
              padding: const EdgeInsets.all(15),
              shadowOffset: const Offset(3, 3),
              color: charge.isSettled
                  ? NeedloopColors.surfaceMuted.withValues(alpha: 0.65)
                  : NeedloopColors.surface,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          charge.itemName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isOwner
                              ? '${charge.debtorName} owes you'
                              : 'Owed to ${charge.ownerName}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: NeedloopColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${charge.reason} · ${formatRelativeTime(charge.createdAt)}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupees(charge.amountRupees),
                        style: tabularStyle(
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            color: charge.isSettled
                                ? NeedloopColors.live
                                : NeedloopColors.signal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (charge.isSettled)
                        const Text(
                          'PAID',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: NeedloopColors.live,
                          ),
                        )
                      else if (isOwner)
                        IntrinsicWidth(
                          child: SignalButton(
                            label: 'Mark paid',
                            backgroundColor: NeedloopColors.claimed,
                            compact: true,
                            isLoading:
                                pendingBorrowItemId == charge.borrowItemId,
                            onPressed: () => onMarkPaid(charge),
                          ),
                        )
                      else
                        const Text(
                          'DUE',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: NeedloopColors.signal,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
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
                      : 'Lent a pen, charger, or book? Enter its exact cost — anything above ₹5 is automatically charged to the friend\'s account if not returned.',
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
