import 'package:flutter/material.dart';

import '../utils/date_labels.dart';

class WeekDots extends StatelessWidget {
  const WeekDots({
    super.key,
    required this.isDone,
    required this.today,
    this.dotSize = 26,
    this.showLabels = true,
  });

  final bool Function(DateTime date) isDone;
  final DateTime today;
  final double dotSize;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        for (var offset = 6; offset >= 0; offset--)
          Expanded(
            child: Builder(
              builder: (context) {
                final date = DateTime(
                  today.year,
                  today.month,
                  today.day - offset,
                );
                final done = isDone(date);
                final isToday = isSameDay(date, today);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (showLabels) ...<Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            shortWeekday(date),
                            maxLines: 1,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isToday
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                              fontWeight:
                                  isToday ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Semantics(
                        label:
                            '${weekdayName(date)}: ${done ? 'completed' : 'not completed'}',
                        child: ExcludeSemantics(
                          child: Container(
                            width: dotSize,
                            height: dotSize,
                            decoration: BoxDecoration(
                              color: done
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isToday || done
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                width: isToday ? 2.5 : 1,
                              ),
                            ),
                            child: done
                                ? Icon(
                                    Icons.check_rounded,
                                    size: dotSize * 0.62,
                                    color: scheme.onPrimary,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
