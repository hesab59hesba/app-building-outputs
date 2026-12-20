import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return SizedBox(
      height: 188,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final DayProgress day in days)
            Expanded(
              child: Semantics(
                label: day.total == 0
                    ? '${weekdayLong(day.date)}: no habits yet'
                    : '${weekdayLong(day.date)}: ${day.completed} of ${day.total} habits complete',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          day.total == 0
                              ? '–'
                              : '${day.completed}/${day.total}',
                          style: text.labelSmall?.copyWith(
                            color: day.isToday
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                day.isToday ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        height: 8 + (92 * day.ratio),
                        width: 20,
                        decoration: BoxDecoration(
                          color: day.ratio > 0
                              ? (day.isToday
                                  ? scheme.primary
                                  : scheme.secondary)
                              : scheme.outlineVariant.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          day.isToday ? 'Today' : weekdayShort(day.date),
                          style: text.labelSmall?.copyWith(
                            color: day.isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                day.isToday ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
