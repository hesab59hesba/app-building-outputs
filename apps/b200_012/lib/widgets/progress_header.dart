import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.store});

  final HabitStore store;

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _label(DateTime date) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(date, now)) {
      return 'Today';
    }
    final yesterday = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    if (DateUtils.isSameDay(date, yesterday)) {
      return 'Yesterday';
    }
    final tomorrow = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    if (DateUtils.isSameDay(date, tomorrow)) {
      return 'Tomorrow';
    }
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    final year = date.year == now.year ? '' : ', ${date.year}';
    return '$weekday, $month ${date.day}$year';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final date = store.selectedDate;
    final total = store.habits.length;
    final done = store.completedCount(date);
    final progress = store.progressFor(date);
    final percent = (progress * 100).round();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Previous day',
                  onPressed: () => store.shiftDay(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        _label(date),
                        style: theme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$done of $total completed',
                        style: theme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Next day',
                  onPressed: () => store.shiftDay(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            if (!store.isToday)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: store.selectToday,
                  icon: const Icon(Icons.event_available, size: 18),
                  label: const Text('Back to today'),
                ),
              ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.secondaryContainer,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '$percent% done',
                  style: theme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${store.totalCompletions} total check-ins',
                  style: theme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
