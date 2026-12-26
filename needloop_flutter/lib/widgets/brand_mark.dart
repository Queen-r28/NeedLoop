// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Custom geometric beacon emblem representing needloop's real-time signal loop.
class NeedloopBeaconMark extends StatelessWidget {
  const NeedloopBeaconMark({
    super.key,
    this.size = 38,
    this.backgroundColor = NeedloopColors.ink,
    this.accentColor = NeedloopColors.signal,
  });

  final double size;
  final Color backgroundColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: NeedloopColors.ink, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: NeedloopColors.ink.withValues(alpha: 0.25),
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _BeaconGlyphPainter(accentColor: accentColor),
      ),
    );
  }
}

class _BeaconGlyphPainter extends CustomPainter {
  const _BeaconGlyphPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..color = NeedloopColors.surface;

    // Outer loop arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * 0.29),
      -2.3,
      4.5,
      false,
      ringPaint,
    );

    // Core pulsing node
    canvas.drawCircle(
      center,
      size.width * 0.12,
      Paint()..color = accentColor,
    );

    // Satellite helper node on the arc gap
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.24, center.dy - size.width * 0.22),
      size.width * 0.075,
      Paint()..color = NeedloopColors.live,
    );
  }

  @override
  bool shouldRepaint(covariant _BeaconGlyphPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

/// Signature brand lockup pairing [NeedloopBeaconMark] with the wordmark.
class NeedloopWordmark extends StatelessWidget {
  const NeedloopWordmark({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeedloopBeaconMark(size: large ? 42 : 32),
        SizedBox(width: large ? 11 : 9),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'needloop',
              maxLines: 1,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: large ? 42 : 22,
                letterSpacing: large ? -1.6 : -0.7,
                height: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Editorial product preview stack displayed on tablet/desktop Home screen to
/// communicate how the live room board works at a single glance.
class SignalBoardPreviewShowcase extends StatelessWidget {
  const SignalBoardPreviewShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Subtle decorative radar rings behind preview stack
          Positioned(
            right: -12,
            top: -18,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(220, 220),
                painter: _RadarRingsPainter(),
              ),
            ),
          ),
          // Card 3 (back) — Resolved
          Positioned(
            left: 16,
            right: 26,
            top: 178,
            child: Transform.rotate(
              angle: -0.014,
              child: const _PreviewNeedCard(
                category: 'Supply',
                categoryIcon: Icons.inventory_2_outlined,
                statusLabel: 'RESOLVED',
                statusBg: NeedloopColors.liveSoft,
                railColor: NeedloopColors.live,
                title: 'Extra whiteboard markers',
                meta: 'Room 204 · Resolved by Dev',
              ),
            ),
          ),
          // Card 2 (middle) — Claimed
          Positioned(
            left: 26,
            right: 6,
            top: 88,
            child: Transform.rotate(
              angle: 0.012,
              child: const _PreviewNeedCard(
                category: 'Tech',
                categoryIcon: Icons.usb_rounded,
                statusLabel: 'CLAIMED',
                statusBg: NeedloopColors.claimedSoft,
                railColor: NeedloopColors.claimed,
                title: 'HDMI-to-USB-C adapter for demo',
                meta: 'Stage left · Priya is on it',
              ),
            ),
          ),
          // Card 1 (front) — Urgent Open
          const Positioned(
            left: 0,
            right: 42,
            top: 0,
            child: _PreviewNeedCard(
              category: 'Tech',
              categoryIcon: Icons.bolt_rounded,
              statusLabel: 'URGENT',
              statusBg: NeedloopColors.signal,
              statusFg: Colors.white,
              railColor: NeedloopColors.signal,
              title: 'Need a 65W laptop charger',
              meta: 'Table 4 · Posted by Maya · just now',
              elevated: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewNeedCard extends StatelessWidget {
  const _PreviewNeedCard({
    required this.category,
    required this.categoryIcon,
    required this.statusLabel,
    required this.statusBg,
    required this.railColor,
    required this.title,
    required this.meta,
    this.statusFg = NeedloopColors.ink,
    this.elevated = false,
  });

  final String category;
  final IconData categoryIcon;
  final String statusLabel;
  final Color statusBg;
  final Color statusFg;
  final Color railColor;
  final String title;
  final String meta;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: NeedloopColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NeedloopColors.ink, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: NeedloopColors.ink.withValues(alpha: elevated ? 0.95 : 0.72),
            offset: Offset(elevated ? 4 : 3, elevated ? 4 : 3),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: NeedloopColors.canvas,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: NeedloopColors.ink,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                categoryIcon,
                                size: 12,
                                color: NeedloopColors.ink,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: NeedloopColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: NeedloopColors.ink,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: statusFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _RadarRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.58, size.height * 0.42);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = NeedloopColors.signal.withValues(alpha: 0.22);

    canvas.drawCircle(center, 46, paint);
    canvas.drawCircle(center, 78, paint);
    canvas.drawCircle(
      center,
      108,
      paint..color = NeedloopColors.ink.withValues(alpha: 0.09),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom-painted progress ring for the Session Ended wrap-up screen.
class ResolutionProgressRing extends StatelessWidget {
  const ResolutionProgressRing({
    super.key,
    required this.resolved,
    required this.total,
    this.size = 112,
  });

  final int resolved;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (resolved / total).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: ratio),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(progress: value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    total <= 0 ? '—' : '$percent%',
                    style: tabularStyle(
                      Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 24,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'resolved',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);

    canvas.drawArc(
      arcRect,
      0,
      6.2831853,
      false,
      Paint()
        ..color = NeedloopColors.surfaceMuted
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (progress > 0) {
      canvas.drawArc(
        arcRect,
        -1.5707963,
        6.2831853 * progress,
        false,
        Paint()
          ..color = NeedloopColors.live
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
