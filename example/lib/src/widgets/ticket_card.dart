// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const double _notchRadius = 12;

/// A paper ticket: two halves with round notches on the sides and a dashed
/// tear line between them.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.top,
    required this.bottom,
    this.color = Colors.white,
    this.dashColor = const Color(0xFFC3CAD6),
  });

  final Widget top;
  final Widget bottom;
  final Color color;
  final Color dashColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipPath(
          clipper: const _TicketHalfClipper(notchAtBottom: true),
          child: ColoredBox(
            color: color,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: top,
            ),
          ),
        ),
        ClipPath(
          clipper: const _TicketHalfClipper(notchAtBottom: false),
          child: ColoredBox(
            color: color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomPaint(
                  size: const Size.fromHeight(2),
                  painter: _DashPainter(dashColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: bottom,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TicketHalfClipper extends CustomClipper<Path> {
  const _TicketHalfClipper({required this.notchAtBottom});

  final bool notchAtBottom;

  @override
  Path getClip(Size size) {
    const corner = Radius.circular(20);
    final card = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: notchAtBottom ? corner : Radius.zero,
          topRight: notchAtBottom ? corner : Radius.zero,
          bottomLeft: notchAtBottom ? Radius.zero : corner,
          bottomRight: notchAtBottom ? Radius.zero : corner,
        ),
      );
    final y = notchAtBottom ? size.height : 0.0;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: _notchRadius))
      ..addOval(
        Rect.fromCircle(center: Offset(size.width, y), radius: _notchRadius),
      );
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(_TicketHalfClipper oldClipper) =>
      oldClipper.notchAtBottom != notchAtBottom;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 6.0;
    const gap = 5.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (
      var x = _notchRadius + 8;
      x < size.width - _notchRadius - 8;
      x += dash + gap
    ) {
      canvas.drawLine(Offset(x, 1), Offset(x + dash, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}
