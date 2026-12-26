// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for needloop's "Warm Editorial Signal Board" visual system.
///
/// Pairs warm linen paper and deep architectural obsidian with four unmistakable
/// functional signals:
/// - Vermilion ([signal]) for primary CTAs and urgent needs
/// - Ochre ([waiting]) for waiting rooms and open unclaimed needs
/// - Cobalt ([claimed]) for requests actively claimed by a helper
/// - Emerald ([live]) for live sessions and resolved needs
abstract final class NeedloopColors {
  static const canvas = Color(0xFFF4F0E8);
  static const surface = Color(0xFFFFFDF8);
  static const surfaceMuted = Color(0xFFEAE4D8);
  static const ink = Color(0xFF12161E);
  static const inkMuted = Color(0xFF525967);
  static const borderSubtle = Color(0xFFD6CEC0);

  // Primary & Urgent
  static const signal = Color(0xFFDC3918);
  static const signalSoft = Color(0xFFFDE8E3);

  // Live & Resolved
  static const live = Color(0xFF007F56);
  static const liveSoft = Color(0xFFDDF4EC);

  // Waiting & Open
  static const waiting = Color(0xFFA35C00);
  static const waitingSoft = Color(0xFFFCEFD8);

  // Claimed (distinct from urgent red)
  static const claimed = Color(0xFF224E9E);
  static const claimedSoft = Color(0xFFE3ECFB);

  // Ended / Neutral
  static const ended = Color(0xFF5D6573);
  static const endedSoft = Color(0xFFE8EAEE);

  // Error
  static const error = Color(0xFFB91C1C);
  static const errorSoft = Color(0xFFFEECEC);

  /// Deterministic avatar accents for participants inside a room.
  static const avatarPalette = [
    Color(0xFF12161E),
    Color(0xFF224E9E),
    Color(0xFF007F56),
    Color(0xFF7B3FA0),
    Color(0xFFA35C00),
    Color(0xFF0F6B7A),
  ];

  static Color avatarFor(String name) {
    if (name.isEmpty) return ink;
    var hash = 0;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return avatarPalette[hash % avatarPalette.length];
  }
}

/// Shared layout breakpoints for desktop, laptop, tablet, and mobile.
abstract final class NeedloopBreakpoints {
  static const double tablet = 720;
  static const double desktop = 960;
  static const double wideBoard = 1080;
}

/// Builds the Material 3 theme backed by Bricolage Grotesque + DM Sans.
ThemeData buildNeedloopTheme() {
  final baseText = GoogleFonts.dmSansTextTheme();
  final displayFont = GoogleFonts.bricolageGrotesque();

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: NeedloopColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: NeedloopColors.signal,
      onPrimary: Colors.white,
      secondary: NeedloopColors.ink,
      onSecondary: NeedloopColors.surface,
      surface: NeedloopColors.surface,
      onSurface: NeedloopColors.ink,
      error: NeedloopColors.error,
      onError: Colors.white,
    ),
    textTheme: baseText.copyWith(
      displaySmall: displayFont.copyWith(
        fontSize: 38,
        height: 1.04,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.3,
        color: NeedloopColors.ink,
      ),
      headlineMedium: displayFont.copyWith(
        fontSize: 26,
        height: 1.12,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: NeedloopColors.ink,
      ),
      titleLarge: displayFont.copyWith(
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: NeedloopColors.ink,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: NeedloopColors.ink,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 15.5,
        height: 1.48,
        color: NeedloopColors.ink,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 14,
        height: 1.45,
        color: NeedloopColors.inkMuted,
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NeedloopColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: GoogleFonts.dmSans(
        color: NeedloopColors.inkMuted.withValues(alpha: 0.68),
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NeedloopColors.ink, width: 1.7),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: NeedloopColors.ink,
          width: 1.7,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NeedloopColors.signal, width: 2.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NeedloopColors.error, width: 1.7),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NeedloopColors.error, width: 2.3),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: NeedloopColors.ink.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: NeedloopColors.ink,
      contentTextStyle: GoogleFonts.dmSans(
        color: NeedloopColors.surface,
        fontWeight: FontWeight.w600,
        fontSize: 13.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: NeedloopColors.surface.withValues(alpha: 0.14),
        ),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: NeedloopColors.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: GoogleFonts.dmSans(
        color: NeedloopColors.surface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Text style for crisp, scannable 6-character room codes.
TextStyle roomCodeTextStyle({
  double fontSize = 28,
  Color color = NeedloopColors.ink,
  double letterSpacing = 3.2,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: FontWeight.w800,
    letterSpacing: letterSpacing,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Tabular numeral helper so live counters never shift horizontally.
TextStyle tabularStyle(TextStyle? base) {
  return (base ?? const TextStyle()).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Architectural bordered card with crisp offset depth echoing event passes.
class SignalCard extends StatelessWidget {
  const SignalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = NeedloopColors.surface,
    this.borderColor = NeedloopColors.ink,
    this.borderWidth = 1.9,
    this.shadowOffset = const Offset(4, 4),
    this.radius = 20,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final Offset shadowOffset;
  final double radius;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: shadowOffset == Offset.zero
            ? null
            : [
                BoxShadow(
                  color: NeedloopColors.ink.withValues(alpha: 0.92),
                  offset: shadowOffset,
                  blurRadius: 0,
                ),
              ],
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Tactile physical-keycap button with hover highlight and press-collapse motion.
class SignalButton extends StatefulWidget {
  const SignalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = NeedloopColors.signal,
    this.foregroundColor = Colors.white,
    this.isLoading = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isLoading;
  final bool compact;

  @override
  State<SignalButton> createState() => _SignalButtonState();
}

class _SignalButtonState extends State<SignalButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final offset = !enabled
        ? 0.0
        : _pressed
        ? 0.5
        : _hovered
        ? 4.0
        : 3.0;
    final translate = !enabled
        ? 0.0
        : _pressed
        ? 2.5
        : _hovered
        ? -1.0
        : 0.0;

    final radius = BorderRadius.circular(widget.compact ? 11 : 14);
    final minHeight = widget.compact ? 38.0 : 52.0;
    final hPad = widget.compact ? 13.0 : 16.0;
    final vPad = widget.compact ? 8.0 : 12.0;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: () => setState(() => _pressed = false),
        onTap: enabled ? widget.onPressed : null,
        child: Semantics(
          button: true,
          enabled: enabled,
          label: widget.label,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(translate, translate, 0),
            constraints: BoxConstraints(minHeight: minHeight),
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            decoration: BoxDecoration(
              color: enabled
                  ? widget.backgroundColor
                  : NeedloopColors.surfaceMuted,
              borderRadius: radius,
              border: Border.all(
                color: enabled
                    ? NeedloopColors.ink
                    : NeedloopColors.ink.withValues(alpha: 0.28),
                width: widget.compact ? 1.6 : 1.9,
              ),
              boxShadow: offset > 0
                  ? [
                      BoxShadow(
                        color: NeedloopColors.ink,
                        offset: Offset(offset, offset),
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: widget.compact ? 15 : 20,
                      height: widget.compact ? 15 : 20,
                      child: CircularProgressIndicator(
                        strokeWidth: widget.compact ? 2.0 : 2.4,
                        color: widget.foregroundColor,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            size: widget.compact ? 16 : 19,
                            color: enabled
                                ? widget.foregroundColor
                                : NeedloopColors.inkMuted,
                          ),
                          SizedBox(width: widget.compact ? 6 : 8),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  fontSize: widget.compact ? 12.5 : 14,
                                  fontWeight: FontWeight.w800,
                                  color: enabled
                                      ? widget.foregroundColor
                                      : NeedloopColors.inkMuted,
                                ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Atmospheric warm paper backdrop with subtle ambient washes and dot grid.
class SignalBackdrop extends StatelessWidget {
  const SignalBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NeedloopColors.canvas,
              gradient: RadialGradient(
                center: const Alignment(0.85, -0.82),
                radius: 1.05,
                colors: [
                  NeedloopColors.signalSoft.withValues(alpha: 0.72),
                  NeedloopColors.canvas.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.92, 0.9),
                radius: 0.95,
                colors: [
                  NeedloopColors.liveSoft.withValues(alpha: 0.55),
                  NeedloopColors.canvas.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _DotGridPainter()),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = NeedloopColors.ink.withValues(alpha: 0.065)
      ..style = PaintingStyle.fill;
    const step = 28.0;
    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.15, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Perforated horizontal divider evoking physical event passes and tickets.
class TicketDivider extends StatelessWidget {
  const TicketDivider({
    super.key,
    this.color = NeedloopColors.borderSubtle,
    this.height = 1,
  });

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _DashedLinePainter(color: color, strokeWidth: height),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 5.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Crisp inline error/alert banner shared across forms and live screens.
class SignalErrorBanner extends StatelessWidget {
  const SignalErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: NeedloopColors.errorSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NeedloopColors.error, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: NeedloopColors.error,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: NeedloopColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 6),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: NeedloopColors.error,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                retryLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
