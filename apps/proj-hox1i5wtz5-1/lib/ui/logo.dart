import 'package:flutter/material.dart';

/// The Newsy brand mark: a navy-to-blue rounded badge with a white globe.
///
/// The same mark is the design source for the launcher icon — see README.
class NewsyLogo extends StatelessWidget {
  const NewsyLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _NewsyLogoPainter());
  }
}

class _NewsyLogoPainter extends CustomPainter {
  static const Color _navy = Color(0xFF0B2E6F);
  static const Color _blue = Color(0xFF1E88E5);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect badge = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.shortestSide * 0.3),
    );
    final Paint badgePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_navy, _blue],
      ).createShader(rect);
    canvas.drawRRect(badge, badgePaint);

    final Paint stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.06
      ..strokeCap = StrokeCap.round;

    final Offset center = Offset(size.width * 0.5, size.height * 0.52);
    final double globeRadius = size.width * 0.25;
    canvas.drawCircle(center, globeRadius, stroke);
    canvas.drawLine(
      Offset(center.dx - globeRadius, center.dy),
      Offset(center.dx + globeRadius, center.dy),
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: globeRadius,
        height: globeRadius * 2,
      ),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
