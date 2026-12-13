import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.onToggle});

  final Habit habit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    final doneToday = habit.isDoneOn(today);
    final streak = habit.streak;

    return CheckboxListTile(
      value: doneToday,
      onChanged: (_) => onToggle(),
      secondary: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
      title: Text(
        habit.name,
        style: TextStyle(
          decoration: doneToday ? TextDecoration.lineThrough : null,
          color: doneToday ? colorScheme.outline : null,
        ),
      ),
      subtitle: Row(
        children: [
          for (var i = 6; i >= 0; i--)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: habit.isDoneOn(today.subtract(Duration(days: i)))
                    ? colorScheme.primary
                    : colorScheme.surfaceContainerHighest,
              ),
            ),
          if (streak > 0) ...[
            const SizedBox(width: 8),
            Text('🔥 $streak day streak', style: textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
