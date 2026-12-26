// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/join_url.dart';
import '../core/theme.dart';
import 'room_code_tiles.dart';

/// Event-pass styled modal displaying a scannable QR code and copyable links.
class QrJoinDialog extends StatelessWidget {
  const QrJoinDialog({
    super.key,
    required this.code,
    required this.roomTitle,
  });

  final String code;
  final String roomTitle;

  @override
  Widget build(BuildContext context) {
    final payload = buildRoomQrPayload(code);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SignalCard(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ROOM INVITE PASS',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  fontSize: 10.5,
                                  letterSpacing: 1.2,
                                  color: NeedloopColors.signal,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            roomTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: NeedloopColors.ink,
                    ),
                  ],
                ),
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
                    data: payload,
                    version: QrVersions.auto,
                    size: 204,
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
                const TicketDivider(),
                const SizedBox(height: 16),
                RoomCodeTiles(
                  code: code,
                  tileWidth: 38,
                  tileHeight: 46,
                  fontSize: 20,
                ),
                const SizedBox(height: 10),
                Text(
                  'Scan with any phone camera to join right away',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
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
                        compact: true,
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied room code $code')),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SignalButton(
                        label: 'Copy link',
                        icon: Icons.link_rounded,
                        backgroundColor: NeedloopColors.signal,
                        compact: true,
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: payload));
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Invite link copied'),
                            ),
                          );
                        },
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
  }
}
