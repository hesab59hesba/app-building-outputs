import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_format.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateTime today = dateOnly(DateTime.now());

    return SizedBox(
      height: 176,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((DaySummary day) {
          final bool isToday = isSameDay(day.date, today);
          final double ratio = day.ratio;
          final Color barColor =
              isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.42);

          return Expanded(
            child: Semantics(
              label:
                  '${weekdayName(day.date)}: ${day.completed} of ${day.total} habits done',
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: ratio == 0 ? 0.035 : ratio,
                            ),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            builder: (
                              BuildContext context,
                              double value,
                              Widget? child,
                            ) {
                              return Container(
                                width: 26,
                                height: (120 * value).clamp(6.0, 120.0),
                                decoration: BoxDecoration(
                                  color: ratio == 0
                                      ? scheme.surfaceContainerHighest
                                      : barColor,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayShort(day.date),
                        style: textTheme.labelMedium?.copyWith(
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
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
