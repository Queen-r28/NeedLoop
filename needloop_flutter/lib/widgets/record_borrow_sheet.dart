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
/// Displays a live rule preview: items costing strictly above ₹5 require return;
/// items costing ₹5 or less are saved as "no return required".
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
                                'OWNER ENTRY · ₹5 RULE',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontSize: 10.5,
                                      letterSpacing: 1.2,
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
                                  setState(() {});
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
                    _CostRulePreviewBanner(cost: cost),
                    const SizedBox(height: 12),
                    Text(
                      "Friend's email (optional)",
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
                        hintText: 'Shows this record in their saved activity',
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
                      label: 'Save borrow record',
                      icon: Icons.bookmark_add_outlined,
                      backgroundColor:
                          (cost != null && cost > borrowReturnThresholdRupees)
                          ? NeedloopColors.signal
                          : NeedloopColors.ink,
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

class _CostRulePreviewBanner extends StatelessWidget {
  const _CostRulePreviewBanner({required this.cost});

  final double? cost;

  @override
  Widget build(BuildContext context) {
    if (cost == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: NeedloopColors.canvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NeedloopColors.borderSubtle, width: 1.4),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.rule_rounded,
              size: 18,
              color: NeedloopColors.inkMuted,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Enter the cost: items above ₹5 must be returned by your friend.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final mustReturn = cost! > borrowReturnThresholdRupees;
    final bg = mustReturn ? NeedloopColors.signalSoft : NeedloopColors.liveSoft;
    final fg = mustReturn ? NeedloopColors.signal : NeedloopColors.live;
    final icon = mustReturn
        ? Icons.assignment_return_outlined
        : Icons.check_circle_outline_rounded;
    final text = mustReturn
        ? 'Return required — ${formatRupees(cost!)} is above ₹5. Your friend must return this product.'
        : 'No return required — ${formatRupees(cost!)} is ₹5 or less.';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: fg),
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
