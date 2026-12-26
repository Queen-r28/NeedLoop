// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:needloop_client/needloop_client.dart';

import '../core/theme.dart';

/// Compact pill displaying the room's lifecycle state (`waiting`, `live`, `ended`).
class StatusPill extends StatefulWidget {
  const StatusPill({super.key, required this.status});

  final RoomStatus status;

  @override
  State<StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<StatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant StatusPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.status == RoomStatus.ended) {
      _pulseController
        ..stop()
        ..value = 0;
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg, shouldPulse) = switch (widget.status) {
      RoomStatus.waiting => (
        'WAITING',
        NeedloopColors.waitingSoft,
        NeedloopColors.waiting,
        true,
      ),
      RoomStatus.live => (
        'LIVE',
        NeedloopColors.liveSoft,
        NeedloopColors.live,
        true,
      ),
      RoomStatus.ended => (
        'ENDED',
        NeedloopColors.endedSoft,
        NeedloopColors.ended,
        false,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NeedloopColors.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final value = _pulseController.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (shouldPulse)
                    Container(
                      width: 8 + (value * 6),
                      height: 8 + (value * 6),
                      decoration: BoxDecoration(
                        color: fg.withValues(alpha: 0.28 * (1 - value)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: fg,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 10.5,
              letterSpacing: 1.0,
              color: NeedloopColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
