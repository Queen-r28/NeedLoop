// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Displays a 6-character join code as crisp segmented pass tiles (`H A C K 7 K`).
class RoomCodeTiles extends StatelessWidget {
  const RoomCodeTiles({
    super.key,
    required this.code,
    this.tileWidth = 42,
    this.tileHeight = 52,
    this.fontSize = 24,
  });

  final String code;
  final double tileWidth;
  final double tileHeight;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final chars = code.toUpperCase().split('');
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final ch in chars)
          Container(
            width: tileWidth,
            height: tileHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NeedloopColors.surface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: NeedloopColors.ink, width: 1.8),
              boxShadow: const [
                BoxShadow(
                  color: NeedloopColors.ink,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: Text(
              ch,
              style: roomCodeTextStyle(
                fontSize: fontSize,
                letterSpacing: 0,
              ),
            ),
          ),
      ],
    );
  }
}
