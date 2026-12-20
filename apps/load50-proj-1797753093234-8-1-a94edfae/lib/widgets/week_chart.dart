import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.days,
    required this.habits,
  });

  final List<DateTime> days;
  final List<Habit> habits;

  static const List<String> _weekdayLabels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = startOfDay(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: days.map((day) {
              final count = habits.where((habit) => habit.isDoneOn(day)).length;
              final fraction = habits.isEmpty ? 0.0 : count / habits.length;
              final isToday = day == today;
              final label = _weekdayLabels[day.weekday - 1];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: math.max(0.05, fraction),
                            widthFactor: 0.62,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isToday
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.38),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: textTheme.labelSmall?.copyWith(
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
