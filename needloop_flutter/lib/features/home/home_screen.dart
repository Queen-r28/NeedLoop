// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:needloop_client/needloop_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../core/join_url.dart';
import '../../core/theme.dart';
import '../../providers/auth_providers.dart';
import '../../providers/borrow_providers.dart';
import '../../providers/room_providers.dart';
import '../../widgets/brand_mark.dart';
import '../borrow/borrow_ledger_screen.dart';

enum _HomeMode { join, create }

/// Anonymous room entry screen with an asymmetric split hero on desktop/laptop
/// and a focused single-column flow on tablet/mobile.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _nicknameController = TextEditingController();
  final _codeController = TextEditingController();
  final _roomTitleController = TextEditingController();
  _HomeMode _mode = _HomeMode.join;
  bool _detectedFromQr = false;
  bool _didPrefillNickname = false;
  String? _localValidationError;

  @override
  void initState() {
    super.initState();
    final initialCode = readInitialJoinCode();
    if (initialCode != null) {
      _codeController.text = initialCode;
      _mode = _HomeMode.join;
      _detectedFromQr = true;
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _codeController.dispose();
    _roomTitleController.dispose();
    super.dispose();
  }

  void _switchMode(_HomeMode mode) {
    setState(() {
      _mode = mode;
      _localValidationError = null;
    });
    ref.read(roomActionProvider.notifier).clearError();
  }

  void _clearErrors() {
    if (_localValidationError != null) {
      setState(() => _localValidationError = null);
    }
    ref.read(roomActionProvider.notifier).clearError();
  }

  Future<void> _submit() async {
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      setState(
        () => _localValidationError =
            'Pick a quick nickname so people know who you are.',
      );
      return;
    }

    setState(() => _localValidationError = null);

    if (_mode == _HomeMode.join) {
      final code = _codeController.text.trim().toUpperCase();
      if (code.length != 6) {
        setState(
          () => _localValidationError = 'Enter the 6-character room code.',
        );
        return;
      }
      await ref
          .read(roomActionProvider.notifier)
          .joinRoom(code: code, nickname: nickname);
    } else {
      final title = _roomTitleController.text.trim();
      if (title.isEmpty) {
        setState(
          () => _localValidationError =
              'Give your room a short name (e.g., Hall B Hackathon).',
        );
        return;
      }
      await ref
          .read(roomActionProvider.notifier)
          .createRoom(title: title, nickname: nickname);
    }
  }

  Future<void> _openBorrowLedger() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BorrowLedgerScreen(),
      ),
    );
  }

  Future<void> _signOut() async {
    ref.read(roomActionProvider.notifier).leaveRoom();
    await ref.read(serverpodClientProvider).auth.signOutDevice();
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(roomActionProvider);
    final isAuthed = ref.watch(isAuthenticatedProvider);
    final profile = isAuthed
        ? ref.watch(userProfileProvider).valueOrNull
        : null;
    final borrowItems = isAuthed
        ? (ref.watch(borrowActivityProvider).valueOrNull ??
              const <BorrowItem>[])
        : const <BorrowItem>[];
    final accountSummary = isAuthed
        ? ref.watch(accountSummaryProvider).valueOrNull
        : null;
    final pendingReturns = borrowItems
        .where((i) => i.status == BorrowStatus.borrowed)
        .length;
    final dueRupees = accountSummary?.totalDueToPayRupees ?? 0;

    if (!_didPrefillNickname &&
        profile != null &&
        _nicknameController.text.isEmpty) {
      _didPrefillNickname = true;
      _nicknameController.text = resolveUserDisplayName(profile);
    }

    final isLoading = actionState.isLoading;
    final errorMessage =
        _localValidationError ??
        (actionState.hasError ? actionState.error.toString() : null);

    final entryCard = _EntryPassCard(
      mode: _mode,
      nicknameController: _nicknameController,
      codeController: _codeController,
      roomTitleController: _roomTitleController,
      isLoading: isLoading,
      errorMessage: errorMessage,
      onModeChanged: _switchMode,
      onFieldChanged: _clearErrors,
      onSubmit: _submit,
    );

    return Scaffold(
      body: SignalBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              if (isAuthed)
                _SignedInTopBar(
                  displayName: resolveUserDisplayName(profile),
                  email: profile?.email,
                  pendingReturns: pendingReturns,
                  dueRupees: dueRupees,
                  onOpenBorrowLedger: _openBorrowLedger,
                  onSignOut: _signOut,
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop =
                        constraints.maxWidth >= NeedloopBreakpoints.desktop;

                    return Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 40 : 20,
                          vertical: isDesktop ? 28 : 20,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isDesktop ? 1080 : 480,
                          ),
                          child: isDesktop
                              ? _DesktopHeroLayout(
                                  hasQrCode: _detectedFromQr,
                                  entryCard: entryCard,
                                )
                              : _CompactHeroLayout(
                                  hasQrCode: _detectedFromQr,
                                  entryCard: entryCard,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopHeroLayout extends StatelessWidget {
  const _DesktopHeroLayout({
    required this.hasQrCode,
    required this.entryCard,
  });

  final bool hasQrCode;
  final Widget entryCard;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.only(right: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _EyebrowBadge(),
                const SizedBox(height: 18),
                const NeedloopWordmark(large: true),
                const SizedBox(height: 16),
                Text(
                  hasQrCode
                      ? 'Invite code ready — add a nickname and join the room.'
                      : 'Ask the room.\nGet help from someone right next to you.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 30,
                    height: 1.14,
                    letterSpacing: -0.9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'One temporary board for hackathons, workshops, studios, and events. '
                  'Share a code, post what you need, and watch claims update live.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: NeedloopColors.inkMuted,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 28),
                const SignalBoardPreviewShowcase(),
                const SizedBox(height: 24),
                const _HowItWorksStrip(),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                entryCard,
                const SizedBox(height: 16),
                const _FooterTagline(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactHeroLayout extends StatelessWidget {
  const _CompactHeroLayout({
    required this.hasQrCode,
    required this.entryCard,
  });

  final bool hasQrCode;
  final Widget entryCard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: _EyebrowBadge(),
        ),
        const SizedBox(height: 14),
        const NeedloopWordmark(large: true),
        const SizedBox(height: 10),
        Text(
          hasQrCode
              ? 'Invite code detected — add a nickname and hop right in.'
              : 'Share a room code. Post what you need. Get help from someone right next to you.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: NeedloopColors.inkMuted,
          ),
        ),
        const SizedBox(height: 22),
        entryCard,
        const SizedBox(height: 20),
        const _HowItWorksStrip(compact: true),
        const SizedBox(height: 16),
        const _FooterTagline(),
      ],
    );
  }
}

class _EyebrowBadge extends StatelessWidget {
  const _EyebrowBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: NeedloopColors.ink,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: NeedloopColors.signal,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'LIVE ROOM BOARD',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: NeedloopColors.surface,
              fontSize: 10.5,
              letterSpacing: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksStrip extends StatelessWidget {
  const _HowItWorksStrip({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: compact ? 12 : 18,
      runSpacing: 10,
      children: const [
        _StepBadge(number: '1', label: 'Share code or QR'),
        _StepBadge(number: '2', label: 'Post immediate needs'),
        _StepBadge(number: '3', label: 'Claim & resolve live'),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: NeedloopColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: NeedloopColors.ink, width: 1.4),
          ),
          child: Text(
            number,
            style: tabularStyle(
              const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: NeedloopColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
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

class _EntryPassCard extends StatelessWidget {
  const _EntryPassCard({
    required this.mode,
    required this.nicknameController,
    required this.codeController,
    required this.roomTitleController,
    required this.isLoading,
    required this.errorMessage,
    required this.onModeChanged,
    required this.onFieldChanged,
    required this.onSubmit,
  });

  final _HomeMode mode;
  final TextEditingController nicknameController;
  final TextEditingController codeController;
  final TextEditingController roomTitleController;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<_HomeMode> onModeChanged;
  final VoidCallback onFieldChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SignalCard(
      padding: const EdgeInsets.all(24),
      shadowOffset: const Offset(5, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ModeSwitch(mode: mode, onChanged: onModeChanged),
          const SizedBox(height: 22),
          Text(
            'Your nickname',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: nicknameController,
            enabled: !isLoading,
            textInputAction: TextInputAction.next,
            maxLength: 32,
            onChanged: (_) => onFieldChanged(),
            decoration: const InputDecoration(
              hintText: 'e.g., Maya, Sam, Alex',
              counterText: '',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: mode == _HomeMode.join
                ? _JoinFields(
                    key: const ValueKey('join-fields'),
                    controller: codeController,
                    enabled: !isLoading,
                    onChanged: onFieldChanged,
                    onSubmitted: onSubmit,
                  )
                : _CreateFields(
                    key: const ValueKey('create-fields'),
                    controller: roomTitleController,
                    enabled: !isLoading,
                    onChanged: onFieldChanged,
                    onSubmitted: onSubmit,
                  ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 14),
            SignalErrorBanner(message: errorMessage!),
          ],
          const SizedBox(height: 22),
          SignalButton(
            label: mode == _HomeMode.join
                ? 'Join room'
                : 'Create room & get code',
            icon: mode == _HomeMode.join
                ? Icons.login_rounded
                : Icons.add_circle_outline_rounded,
            backgroundColor: mode == _HomeMode.join
                ? NeedloopColors.ink
                : NeedloopColors.signal,
            isLoading: isLoading,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 14),
          const TicketDivider(),
          const SizedBox(height: 12),
          Text(
            mode == _HomeMode.join
                ? 'Ask the host for the 6-character code or scan the QR at the desk.'
                : 'You become the room host with controls to go live and wrap up anytime.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final _HomeMode mode;
  final ValueChanged<_HomeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NeedloopColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeedloopColors.ink, width: 1.7),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'Join room',
              selected: mode == _HomeMode.join,
              onTap: () => onChanged(_HomeMode.join),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'Create room',
              selected: mode == _HomeMode.create,
              onTap: () => onChanged(_HomeMode.create),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? NeedloopColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(color: NeedloopColors.ink, width: 1.5)
                : null,
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x2212161E),
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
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

class _JoinFields extends StatelessWidget {
  const _JoinFields({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '6-character room code',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
          onSubmitted: (_) => onSubmitted(),
          style: roomCodeTextStyle(fontSize: 22, letterSpacing: 4.5),
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            LengthLimitingTextInputFormatter(6),
            _UpperCaseTextFormatter(),
          ],
          decoration: InputDecoration(
            hintText: 'HACK7K',
            hintStyle: roomCodeTextStyle(
              fontSize: 22,
              letterSpacing: 4.5,
              color: NeedloopColors.inkMuted.withValues(alpha: 0.35),
            ),
          ),
        ),
      ],
    );
  }
}

class _CreateFields extends StatelessWidget {
  const _CreateFields({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Room or event name',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 80,
          onChanged: (_) => onChanged(),
          onSubmitted: (_) => onSubmitted(),
          decoration: const InputDecoration(
            hintText: 'e.g., Hall B Hackathon',
            counterText: '',
            prefixIcon: Icon(Icons.meeting_room_outlined),
          ),
        ),
      ],
    );
  }
}

class _FooterTagline extends StatelessWidget {
  const _FooterTagline();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.bolt_rounded,
          size: 16,
          color: NeedloopColors.signal,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            'No sign-up. Instant room sync via code or QR.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SignedInTopBar extends StatelessWidget {
  const _SignedInTopBar({
    required this.displayName,
    required this.email,
    required this.pendingReturns,
    required this.dueRupees,
    required this.onOpenBorrowLedger,
    required this.onSignOut,
  });

  final String displayName;
  final String? email;
  final int pendingReturns;
  final double dueRupees;
  final VoidCallback onOpenBorrowLedger;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: NeedloopColors.avatarFor(displayName),
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: NeedloopColors.ink,
                                  fontSize: 13.5,
                                ),
                          ),
                          if (email != null && email!.isNotEmpty)
                            Text(
                              email!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: onOpenBorrowLedger,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: pendingReturns > 0
                          ? NeedloopColors.signalSoft
                          : NeedloopColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: NeedloopColors.ink,
                        width: 1.6,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: NeedloopColors.ink,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 16,
                          color: pendingReturns > 0
                              ? NeedloopColors.signal
                              : NeedloopColors.ink,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Borrow & Returns',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: NeedloopColors.ink,
                          ),
                        ),
                        if (dueRupees > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: NeedloopColors.signal,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${formatRupees(dueRupees)} due',
                              style: tabularStyle(
                                const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ] else if (pendingReturns > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: NeedloopColors.signal,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$pendingReturns',
                              style: tabularStyle(
                                const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: NeedloopColors.ink,
                ),
                onPressed: onSignOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
