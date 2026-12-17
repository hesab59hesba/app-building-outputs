import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PaperBackdrop extends StatelessWidget {
  const PaperBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PaperPainter(
          dotColor: theme.colorScheme.onSurface.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.05 : 0.035,
          ),
          ringColor: theme.colorScheme.primary.withValues(alpha: 0.07),
          warmColor: context.palette.accent.withValues(alpha: 0.05),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter({
    required this.dotColor,
    required this.ringColor,
    required this.warmColor,
  });

  final Color dotColor;
  final Color ringColor;
  final Color warmColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = dotColor;
    for (double x = 14; x < size.width; x += 28) {
      for (double y = 18; y < size.height; y += 28) {
        canvas.drawCircle(Offset(x, y), 1.05, dotPaint);
      }
    }

    final warmPaint = Paint()
      ..shader = RadialGradient(
        colors: [warmColor, warmColor.withValues(alpha: 0)],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.12, size.height * 0.78),
          radius: size.width * 0.55,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.78),
      size.width * 0.55,
      warmPaint,
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ringColor;
    canvas.drawCircle(
      Offset(size.width * 0.96, size.height * 0.12),
      size.width * 0.32,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.96, size.height * 0.12),
      size.width * 0.42,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PaperPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.warmColor != warmColor;
  }
}
