import 'package:flutter/material.dart';

import 'models.dart';

/// Month-view calendar grid. Days with entries show the mood emoji; the
/// selected day is highlighted and today gets an outlined border.
class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.entryFor,
    required this.onDaySelected,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime month;
  final DateTime selectedDay;
  final MoodEntry? Function(DateTime day) entryFor;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  static const List<String> _weekdayLabels = [
    'M', 'T', 'W', 'T', 'F', 'S', 'S',
  ];

  int get _daysInMonth => DateTime(month.year, month.month + 1, 0).day;

  int get _leadingBlanks => month.weekday - DateTime.monday;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${monthNames[month.month - 1]} ${month.year}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: [
                for (final label in _weekdayLabels)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
              childAspectRatio: 0.9,
              children: [
                for (var i = 0; i < _leadingBlanks + _daysInMonth; i++)
                  _buildCell(context, i),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(BuildContext context, int index) {
    final day = index - _leadingBlanks + 1;
    if (day < 1 || day > _daysInMonth) {
      return const SizedBox.shrink();
    }
    final date = DateTime(month.year, month.month, day);
    final entry = entryFor(date);
    final isSelected = dateOnly(date) == dateOnly(selectedDay);
    final isToday = dateOnly(date) == dateOnly(DateTime.now());
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => onDaySelected(date),
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : null,
          borderRadius: BorderRadius.circular(12),
          border: isToday
              ? Border.all(color: colorScheme.primary, width: 1.5)
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$day'),
              if (entry != null) Text(entry.mood.emoji),
            ],
          ),
        ),
      ),
    );
  }
}
