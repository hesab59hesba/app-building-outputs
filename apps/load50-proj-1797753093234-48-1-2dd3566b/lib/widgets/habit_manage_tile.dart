import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'habit_visuals.dart';

enum HabitMenuAction { edit, delete }

class HabitManageTile extends StatelessWidget {
  const HabitManageTile({
    super.key,
    required this.habit,
    required this.streak,
    required this.weekly,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weekly;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = streak > 0
        ? '${streakLabel(streak)}, ${weeklyLabel(weekly, 7)}'
        : 'No current streak, ${weeklyLabel(weekly, 7)}';

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
            child: Row(
              children: <Widget>[
                HabitGlyph(icon: habit.icon, color: habit.color),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<HabitMenuAction>(
                  tooltip: 'Habit options',
                  icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                  onSelected: (action) {
                    switch (action) {
                      case HabitMenuAction.edit:
                        onEdit();
                      case HabitMenuAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<HabitMenuAction>>[
                    PopupMenuItem<HabitMenuAction>(
                      value: HabitMenuAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 12),
                          Flexible(child: Text('Edit habit')),
                        ],
                      ),
                    ),
                    PopupMenuItem<HabitMenuAction>(
                      value: HabitMenuAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 12),
                          Flexible(child: Text('Delete habit')),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
