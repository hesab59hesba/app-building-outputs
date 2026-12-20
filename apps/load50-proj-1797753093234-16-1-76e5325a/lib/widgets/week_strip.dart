import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

const List<String> _weekdayLetters = <String>[
  '',
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.habits,
    required this.selectedDay,
    required this.today,
    required this.onSelect,
  });

  final List<Habit> habits;
  final DateTime selectedDay;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final days = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
    return Row(
      children: [
        for (var i = 0; i < days.length; i += 1) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _DayChip(
              day: days[i],
              selected: isSameDay(days[i], selectedDay),
              isToday: isSameDay(days[i], today),
              done: habits.where((habit) => habit.isDone(days[i])).length,
              total: habits.length,
              onTap: () => onSelect(days[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);

    final background = selected ? scheme.primary : scheme.surfaceContainerHigh;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final muted = selected
        ? scheme.onPrimary.withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;
    final dotColor = selected ? scheme.onPrimary : scheme.success;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${localizations.formatFullDate(day)}, $done of $total habits done',
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isToday && !selected
              ? BorderSide(color: scheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(
                    _weekdayLetters[day.weekday],
                    style: textTheme.labelSmall?.copyWith(color: muted),
                  ),
                ),
                const SizedBox(height: 4),
                ExcludeSemantics(
                  child: Text(
                    '${day.day}',
                    style: textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: SizedBox(
                    height: 6,
                    child: done > 0
                        ? Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
