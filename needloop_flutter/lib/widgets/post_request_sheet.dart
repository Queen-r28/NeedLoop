// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/theme.dart';
import '../providers/help_request_providers.dart';
import '../providers/room_providers.dart';
import 'help_request_card.dart';

/// Opens [PostRequestSheet] as a floating dialog on tablet/desktop or a
/// bottom sheet on mobile.
Future<bool?> showPostRequestModal(BuildContext context) {
  final isWide = MediaQuery.sizeOf(context).width >= NeedloopBreakpoints.tablet;
  if (isWide) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(24),
        child: PostRequestSheet(isDialog: true),
      ),
    );
  }

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PostRequestSheet(),
  );
}

/// Fast modal form for broadcasting an immediate help request to the room.
class PostRequestSheet extends ConsumerStatefulWidget {
  const PostRequestSheet({super.key, this.isDialog = false});

  final bool isDialog;

  @override
  ConsumerState<PostRequestSheet> createState() => _PostRequestSheetState();
}

class _PostRequestSheetState extends ConsumerState<PostRequestSheet> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  HelpRequestCategory _category = HelpRequestCategory.tech;
  bool _isUrgent = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(helpRequestActionProvider.notifier).clearError(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (_localError != null) {
      setState(() => _localError = null);
    }
    ref.read(helpRequestActionProvider.notifier).clearError();
  }

  Future<void> _submit() async {
    final activeRoom = ref.read(activeSessionProvider)?.room;
    if (activeRoom != null && activeRoom.status != RoomStatus.live) {
      setState(
        () => _localError = 'This room is no longer accepting new requests.',
      );
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _localError = 'Describe what you need in a few words.');
      return;
    }

    setState(() => _localError = null);

    final ok = await ref
        .read(helpRequestActionProvider.notifier)
        .postRequest(
          title: title,
          locationHint: _locationController.text.trim(),
          category: _category,
          urgency: _isUrgent
              ? HelpRequestUrgency.urgent
              : HelpRequestUrgency.normal,
        );

    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(helpRequestActionProvider);
    final roomStatus = ref.watch(
      activeSessionProvider.select((s) => s?.room.status),
    );
    final roomEnded = roomStatus != null && roomStatus != RoomStatus.live;
    final isLoading = actionState.isLoading;
    final errorMessage = roomEnded
        ? 'This room is no longer live.'
        : _localError ??
              (actionState.hasError ? actionState.error.toString() : null);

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
                    if (!widget.isDialog) ...[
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
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BROADCAST TO ROOM',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontSize: 10.5,
                                      letterSpacing: 1.2,
                                      color: NeedloopColors.signal,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Post a help request',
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
                              : () => Navigator.of(context).pop(false),
                          icon: const Icon(Icons.close_rounded),
                          color: NeedloopColors.ink,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'What do you need?',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleController,
                      enabled: !isLoading && !roomEnded,
                      autofocus: true,
                      maxLength: 100,
                      onChanged: (_) => _clearErrors(),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Need a USB-C charger or HDMI adapter',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Spot or location (optional)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _locationController,
                      enabled: !isLoading && !roomEnded,
                      maxLength: 60,
                      onChanged: (_) => _clearErrors(),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Table 4, Window side, Stage left',
                        counterText: '',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Category',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in HelpRequestCategory.values)
                          _CategoryChoiceChip(
                            category: category,
                            selected: _category == category,
                            enabled: !isLoading && !roomEnded,
                            onTap: () => setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MouseRegion(
                      cursor: (!isLoading && !roomEnded)
                          ? SystemMouseCursors.click
                          : SystemMouseCursors.basic,
                      child: GestureDetector(
                        onTap: (isLoading || roomEnded)
                            ? null
                            : () => setState(() => _isUrgent = !_isUrgent),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: _isUrgent
                                ? NeedloopColors.signalSoft
                                : NeedloopColors.canvas,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _isUrgent
                                  ? NeedloopColors.signal
                                  : NeedloopColors.ink,
                              width: _isUrgent ? 2.0 : 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                color: _isUrgent
                                    ? NeedloopColors.signal
                                    : NeedloopColors.inkMuted,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mark as urgent',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      'Highlights your request at the top of the board',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _isUrgent,
                                activeThumbColor: Colors.white,
                                activeTrackColor: NeedloopColors.signal,
                                onChanged: (isLoading || roomEnded)
                                    ? null
                                    : (value) =>
                                          setState(() => _isUrgent = value),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 14),
                      SignalErrorBanner(message: errorMessage),
                    ],
                    const SizedBox(height: 18),
                    SignalButton(
                      label: 'Broadcast to room',
                      icon: Icons.send_rounded,
                      backgroundColor: NeedloopColors.signal,
                      isLoading: isLoading,
                      onPressed: roomEnded ? null : _submit,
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

class _CategoryChoiceChip extends StatelessWidget {
  const _CategoryChoiceChip({
    required this.category,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final HelpRequestCategory category;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = helpRequestCategoryMeta(category);
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? NeedloopColors.ink : NeedloopColors.canvas,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: NeedloopColors.ink, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14.5,
                color: selected ? NeedloopColors.surface : NeedloopColors.ink,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? NeedloopColors.surface : NeedloopColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
