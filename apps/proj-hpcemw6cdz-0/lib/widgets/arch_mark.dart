import 'dart:math' as math;

import 'package:flutter/material.dart';

class ArchMark extends StatelessWidget {
  const ArchMark({
    super.key,
    this.size = 64,
    required this.color,
    this.accent,
    this.semanticLabel,
  });

  final double size;
  final Color color;
  final Color? accent;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ArchMarkPainter(color: color, accent: accent ?? color),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: mark);
    }
    return Semantics(label: semanticLabel, image: true, child: mark);
  }
}

class _ArchMarkPainter extends CustomPainter {
  const _ArchMarkPainter({required this.color, required this.accent});

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = math.max(1.3, w * 0.052);

    final archPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final outer = Path()
      ..moveTo(w * 0.15, h * 0.93)
      ..lineTo(w * 0.15, h * 0.59)
      ..cubicTo(w * 0.15, h * 0.33, w * 0.30, h * 0.13, w * 0.50, h * 0.055)
      ..cubicTo(w * 0.70, h * 0.13, w * 0.85, h * 0.33, w * 0.85, h * 0.59)
      ..lineTo(w * 0.85, h * 0.93)
      ..close();
    canvas.drawPath(outer, archPaint);

    final innerPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, stroke * 0.45)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final inner = Path()
      ..moveTo(w * 0.255, h * 0.93)
      ..lineTo(w * 0.255, h * 0.60)
      ..cubicTo(w * 0.255, h * 0.39, w * 0.36, h * 0.22, w * 0.50, h * 0.155)
      ..cubicTo(w * 0.64, h * 0.22, w * 0.745, h * 0.39, w * 0.745, h * 0.60)
      ..lineTo(w * 0.745, h * 0.93);
    canvas.drawPath(inner, innerPaint);

    final leftPage = Path()
      ..moveTo(w * 0.50, h * 0.605)
      ..cubicTo(w * 0.44, h * 0.575, w * 0.38, h * 0.57, w * 0.325, h * 0.59)
      ..lineTo(w * 0.325, h * 0.735)
      ..cubicTo(w * 0.385, h * 0.715, w * 0.445, h * 0.725, w * 0.50, h * 0.765)
      ..close();
    final rightPage = Path()
      ..moveTo(w * 0.50, h * 0.605)
      ..cubicTo(w * 0.56, h * 0.575, w * 0.62, h * 0.57, w * 0.675, h * 0.59)
      ..lineTo(w * 0.675, h * 0.735)
      ..cubicTo(w * 0.615, h * 0.715, w * 0.555, h * 0.725, w * 0.50, h * 0.765)
      ..close();

    final pagePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;
    canvas.drawPath(leftPage, pagePaint);
    canvas.drawPath(rightPage, pagePaint);

    final spinePaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, stroke * 0.32)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.605),
      Offset(w * 0.50, h * 0.765),
      spinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchMarkPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.accent != accent;
  }
}
