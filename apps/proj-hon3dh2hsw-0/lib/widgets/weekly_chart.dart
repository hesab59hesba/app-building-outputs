import 'package:flutter/material.dart';

import '../state/hydration_state.dart';
import '../utils/formatters.dart';

/// Bar chart of the last 7 days relative to the daily goal.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: CustomPaint(
            painter: _BarsPainter(
              days: days,
              color: scheme.primary,
              reachedColor: scheme.tertiary,
              goalLineColor: scheme.outline,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: Text(
                  shortDayLabel(day.date),
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.days,
    required this.color,
    required this.reachedColor,
    required this.goalLineColor,
  });

  /// Headroom above the goal line (1.0 of the chart height maps to the goal).
  static const _scale = 1.2;

  final List<DaySummary> days;
  final Color color;
  final Color reachedColor;
  final Color goalLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / days.length;
    final barWidth = slot * 0.5;
    for (var i = 0; i < days.length; i++) {
      final value = days[i].progress.clamp(0.0, _scale);
      final barHeight = value / _scale * size.height;
      if (barHeight <= 0) continue;
      final left = slot * i + (slot - barWidth) / 2;
      final rect = Rect.fromLTWH(left, size.height - barHeight, barWidth, barHeight);
      final paint = Paint()
        ..color = days[i].progress >= 1 ? reachedColor : color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        paint,
      );
    }
    final goalY = size.height - (1 / _scale) * size.height;
    final goalPaint = Paint()
      ..color = goalLineColor
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, goalY), Offset(size.width, goalY), goalPaint);
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) => oldDelegate.days != days;
}
