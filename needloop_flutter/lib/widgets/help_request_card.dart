// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/theme.dart';
import '../providers/help_request_providers.dart';

/// Display label and icon metadata for each [HelpRequestCategory].
(String, IconData) helpRequestCategoryMeta(HelpRequestCategory category) {
  return switch (category) {
    HelpRequestCategory.tech => ('Tech', Icons.usb_rounded),
    HelpRequestCategory.supply => ('Supply', Icons.inventory_2_outlined),
    HelpRequestCategory.info => ('Info', Icons.help_outline_rounded),
    HelpRequestCategory.food => ('Food', Icons.local_cafe_outlined),
    HelpRequestCategory.other => ('Other', Icons.chat_bubble_outline_rounded),
  };
}

/// Formats a UTC timestamp into a concise relative string for the live board.
String formatRelativeTime(DateTime createdAt) {
  final diff = DateTime.now().toUtc().difference(createdAt.toUtc());
  if (diff.inSeconds < 45) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

/// Tactile Signal Board card with a left status accent rail, unmistakable
/// cobalt vs vermilion vs ochre vs emerald state coding, hover lift on desktop,
/// and per-button loading feedback.
class HelpRequestCard extends StatefulWidget {
  const HelpRequestCard({
    super.key,
    required this.request,
    required this.currentParticipantId,
    required this.isHost,
    required this.roomIsLive,
    this.pendingAction,
    this.onClaim,
    this.onResolve,
  });

  final HelpRequest request;
  final int? currentParticipantId;
  final bool isHost;
  final bool roomIsLive;
  final RequestActionKind? pendingAction;
  final VoidCallback? onClaim;
  final VoidCallback? onResolve;

  @override
  State<HelpRequestCard> createState() => _HelpRequestCardState();
}

class _HelpRequestCardState extends State<HelpRequestCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final (categoryLabel, categoryIcon) = helpRequestCategoryMeta(
      request.category,
    );
    final isMine = request.authorId == widget.currentParticipantId;
    final isClaimedByMe =
        request.claimedByParticipantId != null &&
        request.claimedByParticipantId == widget.currentParticipantId;
    final isUrgent =
        request.urgency == HelpRequestUrgency.urgent &&
        request.status != HelpRequestStatus.resolved;
    final isResolved = request.status == HelpRequestStatus.resolved;
    final isClaimed = request.status == HelpRequestStatus.claimed;
    final canResolve =
        widget.roomIsLive &&
        !isResolved &&
        (isMine || isClaimedByMe || widget.isHost);
    final canClaim =
        widget.roomIsLive &&
        request.status == HelpRequestStatus.open &&
        !isMine;

    final (statusLabel, statusBg, statusDot) = switch (request.status) {
      HelpRequestStatus.open => (
        'OPEN',
        NeedloopColors.waitingSoft,
        NeedloopColors.waiting,
      ),
      HelpRequestStatus.claimed => (
        'CLAIMED',
        NeedloopColors.claimedSoft,
        NeedloopColors.claimed,
      ),
      HelpRequestStatus.resolved => (
        'RESOLVED',
        NeedloopColors.liveSoft,
        NeedloopColors.live,
      ),
    };

    final railColor = isResolved
        ? NeedloopColors.live
        : isUrgent
        ? NeedloopColors.signal
        : isClaimed
        ? NeedloopColors.claimed
        : NeedloopColors.waiting;

    final cardColor = isResolved
        ? NeedloopColors.surfaceMuted.withValues(alpha: 0.72)
        : isUrgent
        ? const Color(0xFFFFF8F6)
        : NeedloopColors.surface;

    final shadow = isResolved
        ? 2.0
        : _hovered
        ? 5.0
        : 3.0;
    final translate = (!isResolved && _hovered) ? -1.0 : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: isResolved ? 0.84 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(translate, translate, 0),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: NeedloopColors.ink, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: NeedloopColors.ink.withValues(alpha: 0.92),
                offset: Offset(shadow, shadow),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: railColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _TagPill(
                                    label: categoryLabel,
                                    icon: categoryIcon,
                                    backgroundColor: NeedloopColors.canvas,
                                  ),
                                  if (isUrgent)
                                    const _TagPill(
                                      label: 'URGENT',
                                      icon: Icons.priority_high_rounded,
                                      backgroundColor: NeedloopColors.signal,
                                      foregroundColor: Colors.white,
                                    ),
                                  _StatusBadge(
                                    label: statusLabel,
                                    backgroundColor: statusBg,
                                    dotColor: statusDot,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatRelativeTime(request.createdAt),
                              style: tabularStyle(
                                Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        Text(
                          request.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 17.5,
                                height: 1.24,
                                decoration: isResolved
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isResolved
                                    ? NeedloopColors.inkMuted
                                    : NeedloopColors.ink,
                              ),
                        ),
                        const SizedBox(height: 9),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (request.locationHint != null &&
                                request.locationHint!.trim().isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.place_outlined,
                                    size: 15,
                                    color: NeedloopColors.signal,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      request.locationHint!,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: NeedloopColors.ink,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 9,
                                  backgroundColor: NeedloopColors.avatarFor(
                                    request.authorName,
                                  ),
                                  child: Text(
                                    request.authorName.isNotEmpty
                                        ? request.authorName[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    isMine
                                        ? '${request.authorName} (you)'
                                        : request.authorName,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (isClaimed ||
                            isResolved ||
                            canClaim ||
                            canResolve) ...[
                          const SizedBox(height: 12),
                          const TicketDivider(color: Color(0x3312161E)),
                          const SizedBox(height: 11),
                          _ActionFooter(
                            request: request,
                            isClaimedByMe: isClaimedByMe,
                            isMine: isMine,
                            canClaim: canClaim,
                            canResolve: canResolve,
                            pendingAction: widget.pendingAction,
                            onClaim: widget.onClaim,
                            onResolve: widget.onResolve,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionFooter extends StatelessWidget {
  const _ActionFooter({
    required this.request,
    required this.isClaimedByMe,
    required this.isMine,
    required this.canClaim,
    required this.canResolve,
    required this.pendingAction,
    required this.onClaim,
    required this.onResolve,
  });

  final HelpRequest request;
  final bool isClaimedByMe;
  final bool isMine;
  final bool canClaim;
  final bool canResolve;
  final RequestActionKind? pendingAction;
  final VoidCallback? onClaim;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final helperName = request.claimedByNickname;
    final isBusy = pendingAction != null;
    final isClaiming = pendingAction == RequestActionKind.claim;
    final isResolving = pendingAction == RequestActionKind.resolve;

    if (request.status == HelpRequestStatus.resolved) {
      return Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 17,
            color: NeedloopColors.live,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              helperName != null && helperName.isNotEmpty
                  ? 'Resolved with help from ${isClaimedByMe ? 'you' : helperName}'
                  : 'Marked as resolved',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: NeedloopColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      );
    }

    if (request.status == HelpRequestStatus.claimed) {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.handshake_outlined,
                size: 17,
                color: NeedloopColors.claimed,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  isClaimedByMe
                      ? 'You claimed this'
                      : 'Claimed by ${helperName ?? 'a helper'}',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: NeedloopColors.claimed,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          if (canResolve)
            IntrinsicWidth(
              child: SignalButton(
                label: 'Mark resolved',
                icon: Icons.check_circle_outline_rounded,
                backgroundColor: NeedloopColors.live,
                compact: true,
                isLoading: isResolving,
                onPressed: isBusy ? null : onResolve,
              ),
            ),
        ],
      );
    }

    // Open status
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        if (canClaim)
          IntrinsicWidth(
            child: SignalButton(
              label: "I'm on it",
              icon: Icons.pan_tool_alt_outlined,
              backgroundColor: NeedloopColors.signal,
              compact: true,
              isLoading: isClaiming,
              onPressed: isBusy ? null : onClaim,
            ),
          )
        else if (isMine)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.hourglass_top_rounded,
                size: 14,
                color: NeedloopColors.waiting,
              ),
              const SizedBox(width: 5),
              Text(
                'Waiting for a helper...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        if (canResolve)
          IntrinsicWidth(
            child: SignalButton(
              label: 'Mark resolved',
              icon: Icons.check_circle_outline_rounded,
              backgroundColor: NeedloopColors.surface,
              foregroundColor: NeedloopColors.ink,
              compact: true,
              isLoading: isResolving,
              onPressed: isBusy ? null : onResolve,
            ),
          ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.dotColor,
  });

  final String label;
  final Color backgroundColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NeedloopColors.ink, width: 1.3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.5,
            height: 6.5,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.75,
              color: NeedloopColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    this.foregroundColor = NeedloopColors.ink,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3.5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NeedloopColors.ink, width: 1.3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.35,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
