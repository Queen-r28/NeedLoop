// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/join_url.dart';
import '../core/theme.dart';
import 'qr_join_dialog.dart';
import 'room_code_tiles.dart';

/// Displays the room's 6-character join code with copy, QR modal, and optional
/// inline QR preview (used on wide-screen Lobby stage layouts).
class RoomCodeBadge extends StatelessWidget {
  const RoomCodeBadge({
    super.key,
    required this.code,
    required this.roomTitle,
    this.compact = false,
    this.showInlineQr = false,
  });

  final String code;
  final String roomTitle;
  final bool compact;
  final bool showInlineQr;

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied room code $code')),
    );
  }

  Future<void> _copyLink(BuildContext context) async {
    final payload = buildRoomQrPayload(code);
    await Clipboard.setData(ClipboardData(text: payload));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invite link copied')),
    );
  }

  void _showQr(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => QrJoinDialog(code: code, roomTitle: roomTitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _CompactPillAction(
            tooltip: 'Copy room code',
            backgroundColor: NeedloopColors.surface,
            onTap: () => _copyCode(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  code,
                  style: roomCodeTextStyle(fontSize: 14, letterSpacing: 2.0),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.copy_rounded,
                  size: 14,
                  color: NeedloopColors.ink,
                ),
              ],
            ),
          ),
          _CompactPillAction(
            tooltip: 'Show QR invite',
            backgroundColor: NeedloopColors.signalSoft,
            onTap: () => _showQr(context),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.qr_code_2_rounded,
                  size: 17,
                  color: NeedloopColors.ink,
                ),
                SizedBox(width: 4),
                Text(
                  'QR',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: NeedloopColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final qrPayload = buildRoomQrPayload(code);

    return SignalCard(
      color: NeedloopColors.signalSoft,
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                size: 15,
                color: NeedloopColors.signal,
              ),
              const SizedBox(width: 6),
              Text(
                'ROOM JOIN PASS',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  color: NeedloopColors.ink,
                ),
              ),
            ],
          ),
          if (showInlineQr) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: NeedloopColors.ink, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: NeedloopColors.ink,
                    offset: Offset(3, 3),
                  ),
                ],
              ),
              child: QrImageView(
                data: qrPayload,
                version: QrVersions.auto,
                size: 184,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: NeedloopColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: NeedloopColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const TicketDivider(color: Color(0x5512161E)),
          ],
          const SizedBox(height: 16),
          RoomCodeTiles(code: code),
          const SizedBox(height: 10),
          Text(
            showInlineQr
                ? 'Scan the QR or type the 6-character code to hop in.'
                : 'Share this code or QR with everyone in the room.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: NeedloopColors.ink.withValues(alpha: 0.78),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SignalButton(
                  label: 'Copy code',
                  icon: Icons.copy_rounded,
                  backgroundColor: NeedloopColors.surface,
                  foregroundColor: NeedloopColors.ink,
                  compact: showInlineQr,
                  onPressed: () => _copyCode(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SignalButton(
                  label: showInlineQr ? 'Copy link' : 'Show QR',
                  icon: showInlineQr
                      ? Icons.link_rounded
                      : Icons.qr_code_2_rounded,
                  backgroundColor: NeedloopColors.ink,
                  foregroundColor: NeedloopColors.surface,
                  compact: showInlineQr,
                  onPressed: () =>
                      showInlineQr ? _copyLink(context) : _showQr(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactPillAction extends StatelessWidget {
  const _CompactPillAction({
    required this.tooltip,
    required this.backgroundColor,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final Color backgroundColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: NeedloopColors.ink, width: 1.6),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
