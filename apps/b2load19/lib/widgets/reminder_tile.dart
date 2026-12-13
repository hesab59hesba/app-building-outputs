import 'package:flutter/material.dart';

import '../models.dart';

/// A single list row: pet, task, time, done checkbox. Swipe left to delete.
class ReminderTile extends StatelessWidget {
  const ReminderTile({
    super.key,
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
  });

  final PetReminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(reminder.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        elevation: 0,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        child: ListTile(
          onTap: onToggle,
          leading: CircleAvatar(
            backgroundColor: scheme.secondaryContainer,
            foregroundColor: scheme.onSecondaryContainer,
            child: Icon(reminder.task.icon, size: 20),
          ),
          title: Text(
            '${reminder.petName} · ${reminder.task.label}',
            style: TextStyle(
              decoration:
                  reminder.done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(reminder.time.format(context)),
          trailing: Checkbox(
            value: reminder.done,
            onChanged: (_) => onToggle(),
          ),
        ),
      ),
    );
  }
}
