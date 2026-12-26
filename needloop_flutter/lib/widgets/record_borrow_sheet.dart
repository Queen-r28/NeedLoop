// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/theme.dart';
import '../providers/borrow_providers.dart';

/// Opens [RecordBorrowSheet] as a floating dialog on tablet/desktop or a
/// bottom sheet on mobile.
Future<BorrowItem?> showRecordBorrowModal(
  BuildContext context, {
  int? roomId,
  String? initialBorrowerName,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= NeedloopBreakpoints.tablet;
  if (isWide) {
    return showDialog<BorrowItem>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: RecordBorrowSheet(
          isDialog: true,
          roomId: roomId,
          initialBorrowerName: initialBorrowerName,
        ),
      ),
    );
  }

  return showModalBottomSheet<BorrowItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => RecordBorrowSheet(
      roomId: roomId,
      initialBorrowerName: initialBorrowerName,
    ),
  );
}

/// Modal form where a product owner records a borrowed item and its cost (₹).
///
/// Displays a live rule preview: items costing strictly above ₹5 require return
/// and automatically charge the exact product cost to the friend's account if
/// unreturned past the deadline or marked unable to return.
class RecordBorrowSheet extends ConsumerStatefulWidget {
  const RecordBorrowSheet({
    super.key,
    this.isDialog = false,
    this.roomId,
    this.initialBorrowerName,
  });

  final bool isDialog;
  final int? roomId;
  final String? initialBorrowerName;

  @override
  ConsumerState<RecordBorrowSheet> createState() => _RecordBorrowSheetState();
}

class _RecordBorrowSheetState extends ConsumerState<RecordBorrowSheet> {
  final _itemController = TextEditingController();
  final _borrowerController = TextEditingController();
  final _emailController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  int _returnWindowHours = 24;
  bool _isReturnable = true;
  bool _returnableManuallySet = false;
  bool _nonReturnableConfirmed = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    if (widget.initialBorrowerName != null) {
      _borrowerController.text = widget.initialBorrowerName!;
    }
    Future.microtask(
      () => ref.read(borrowActionProvider.notifier).clearError(),
    );
  }

  @override
  void dispose() {
    _itemController.dispose();
    _borrowerController.dispose();
    _emailController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? get _parsedCost {
    final raw = _costController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return null;
    }
    return parsed;
  }

  void _clearErrors() {
    if (_localError != null) {
      setState(() => _localError = null);
    }
    ref.read(borrowActionProvider.notifier).clearError();
  }

  Future<void> _submit() async {
    final itemName = _itemController.text.trim();
    if (itemName.isEmpty) {
      setState(() => _localError = 'Enter what item was borrowed (e.g., Pen).');
      return;
    }

    final borrowerName = _borrowerController.text.trim();
    if (borrowerName.isEmpty) {
      setState(() => _localError = "Enter your friend's name.");
      return;
    }

    final cost = _parsedCost;
    if (cost == null) {
      setState(() => _localError = 'Enter a valid item cost in rupees (₹).');
      return;
    }

    if (!_isReturnable && !_nonReturnableConfirmed) {
      setState(
        () => _localError =
            'Please check the confirmation box to approve this non-returnable product.',
      );
      return;
    }

    setState(() => _localError = null);

    final created = await ref
        .read(borrowActionProvider.notifier)
        .recordBorrow(
          itemName: itemName,
          borrowerName: borrowerName,
          borrowerEmail: _emailController.text.trim(),
          costRupees: cost,
          notes: _notesController.text.trim(),
          roomId: widget.roomId,
          returnWindowHours: _returnWindowHours,
          isReturnable: _isReturnable,
          nonReturnableConfirmed: _nonReturnableConfirmed,
        );

    if (created != null && mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(borrowActionProvider);
    final isLoading = actionState.isLoading;
    final errorMessage =
        _localError ??
        (actionState.hasError ? actionState.error.toString() : null);

    final cost = _parsedCost;
    final showReturnFlow = _isReturnable;
    final bottomInset = widget.isDialog
        ? 0.0
        : MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SignalCard(
              radius: 24,
              borderWidth: 2.1,
              shadowOffset: const Offset(5, 5),
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!widget.isDialog)
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: NeedloopColors.borderSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OWNER ENTRY · AUTO-CHARGE > ₹5',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontSize: 10.5,
                                      letterSpacing: 1.15,
                                      color: NeedloopColors.signal,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Record a lent item',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(fontSize: 22),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: isLoading
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                          color: NeedloopColors.ink,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Product borrowed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _itemController,
                      enabled: !isLoading,
                      autofocus: true,
                      maxLength: 80,
                      onChanged: (_) => _clearErrors(),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Pilot G2 Pen, Calculator, Charger',
                        counterText: '',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Friend's name",
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _borrowerController,
                                enabled: !isLoading,
                                maxLength: 40,
                                onChanged: (_) => _clearErrors(),
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'e.g., Aarav',
                                  counterText: '',
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cost (₹)',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _costController,
                                enabled: !isLoading,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d{0,6}(\.\d{0,2})?'),
                                  ),
                                ],
                                onChanged: (_) {
                                  _clearErrors();
                                  final parsed = _parsedCost;
                                  setState(() {
                                    if (!_returnableManuallySet &&
                                        parsed != null) {
                                      _isReturnable =
                                          parsed > borrowReturnThresholdRupees;
                                      if (_isReturnable) {
                                        _nonReturnableConfirmed = false;
                                      }
                                    }
                                  });
                                },
                                textInputAction: TextInputAction.next,
                                style: tabularStyle(
                                  Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontSize: 16),
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'e.g., 20',
                                  prefixIcon: Icon(
                                    Icons.currency_rupee_rounded,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Is this product returnable?',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 7),
                    _ReturnableToggle(
                      isReturnable: _isReturnable,
                      enabled: !isLoading,
                      onChanged: (value) {
                        _clearErrors();
                        setState(() {
                          _returnableManuallySet = true;
                          _isReturnable = value;
                          if (value) _nonReturnableConfirmed = false;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _CostRulePreviewBanner(
                      cost: cost,
                      isReturnable: _isReturnable,
                      returnWindowHours: _returnWindowHours,
                    ),
                    if (showReturnFlow) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Return time limit',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final hours in const [1, 5, 12, 24, 72, 168])
                            _WindowChip(
                              label: formatReturnWindowLabel(hours),
                              selected: _returnWindowHours == hours,
                              enabled: !isLoading,
                              onTap: () =>
                                  setState(() => _returnWindowHours = hours),
                            ),
                        ],
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      _NonReturnableConfirmationBox(
                        confirmed: _nonReturnableConfirmed,
                        enabled: !isLoading,
                        onChanged: (value) {
                          _clearErrors();
                          setState(() => _nonReturnableConfirmed = value);
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      "Friend's email (links charge to their account)",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _clearErrors(),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Automatically adds exact cost if unreturned',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Note (optional)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _notesController,
                      enabled: !isLoading,
                      maxLength: 160,
                      onChanged: (_) => _clearErrors(),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Blue ink, return after exam',
                        counterText: '',
                        prefixIcon: Icon(Icons.sticky_note_2_outlined),
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      SignalErrorBanner(message: errorMessage),
                    ],
                    const SizedBox(height: 18),
                    SignalButton(
                      label: _isReturnable
                          ? 'Save returnable record'
                          : 'Approve non-returnable record',
                      icon: _isReturnable
                          ? Icons.bookmark_add_outlined
                          : Icons.verified_outlined,
                      backgroundColor: _isReturnable
                          ? NeedloopColors.signal
                          : (_nonReturnableConfirmed
                                ? NeedloopColors.live
                                : NeedloopColors.ink),
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowChip extends StatelessWidget {
  const _WindowChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? NeedloopColors.ink : NeedloopColors.canvas,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NeedloopColors.ink, width: 1.4),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? NeedloopColors.surface : NeedloopColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReturnableToggle extends StatelessWidget {
  const _ReturnableToggle({
    required this.isReturnable,
    required this.enabled,
    required this.onChanged,
  });

  final bool isReturnable;
  final bool enabled;
  final ValueChanged<bool> onChanged;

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
            child: _ToggleSegment(
              label: 'Returnable',
              icon: Icons.assignment_return_outlined,
              selected: isReturnable,
              enabled: enabled,
              activeColor: NeedloopColors.signalSoft,
              onTap: () => onChanged(true),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ToggleSegment(
              label: 'Non-returnable',
              icon: Icons.check_circle_outline_rounded,
              selected: !isReturnable,
              enabled: enabled,
              activeColor: NeedloopColors.liveSoft,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(color: NeedloopColors.ink, width: 1.4)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? NeedloopColors.ink : NeedloopColors.inkMuted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? NeedloopColors.ink
                        : NeedloopColors.inkMuted,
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

class _NonReturnableConfirmationBox extends StatelessWidget {
  const _NonReturnableConfirmationBox({
    required this.confirmed,
    required this.enabled,
    required this.onChanged,
  });

  final bool confirmed;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? () => onChanged(!confirmed) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(6, 8, 12, 8),
          decoration: BoxDecoration(
            color: confirmed ? NeedloopColors.liveSoft : NeedloopColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: confirmed ? NeedloopColors.live : NeedloopColors.ink,
              width: confirmed ? 1.9 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(
                value: confirmed,
                activeColor: NeedloopColors.live,
                onChanged: enabled ? (v) => onChanged(v == true) : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confirm & approve non-returnable',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      'I approve that this product does not need to be returned. No time limit or payment request will be activated.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CostRulePreviewBanner extends StatelessWidget {
  const _CostRulePreviewBanner({
    required this.cost,
    required this.isReturnable,
    required this.returnWindowHours,
  });

  final double? cost;
  final bool isReturnable;
  final int returnWindowHours;

  @override
  Widget build(BuildContext context) {
    if (!isReturnable) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: NeedloopColors.liveSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NeedloopColors.live, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 19,
              color: NeedloopColors.live,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Non-returnable — confirm below to approve. No return time limit or payment request will activate.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: NeedloopColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (cost == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: NeedloopColors.signalSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NeedloopColors.signal, width: 1.4),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.assignment_return_outlined,
              size: 18,
              color: NeedloopColors.signal,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Returnable — time limit and money request are active. Enter the exact cost in ₹.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: NeedloopColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final windowLabel = formatReturnWindowLabel(returnWindowHours);
    final text =
        'Return required — payment (${formatRupees(cost!)}) activates only 5 hours after you request return OR after the $windowLabel time limit passes.';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: NeedloopColors.signalSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NeedloopColors.signal, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.assignment_return_outlined,
            size: 19,
            color: NeedloopColors.signal,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: NeedloopColors.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
