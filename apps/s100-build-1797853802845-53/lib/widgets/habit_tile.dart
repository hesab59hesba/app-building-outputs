import 'package:flutter/material.dart';

import '../theme.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.emoji,
    required this.name,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final String emoji;
  final String name;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = successColor(context);
    final onSuccess = onSuccessColor(context);
    final streakLabel = streak == 0
        ? 'Start a streak today'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Semantics(
      button: true,
      checked: completed,
      label: name,
      child: Card(
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 24),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: streak > 0
                                ? accentColor(context)
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              streakLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? success : Colors.transparent,
                    border: Border.all(
                      color: completed ? success : scheme.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: completed
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            color: onSuccess,
                            size: 28,
                          )
                        : const SizedBox.shrink(key: ValueKey('todo')),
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

class HabitManageTile extends StatelessWidget {
  const HabitManageTile({
    super.key,
    required this.emoji,
    required this.name,
    required this.completedToday,
    required this.streak,
    required this.onToggle,
    required this.onDelete,
  });

  final String emoji;
  final String name;
  final bool completedToday;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streakText = streak == 0
        ? 'No streak yet'
        : '$streak day${streak == 1 ? '' : 's'} streak';
    final todayText =
        completedToday ? 'Checked off today' : 'Not checked off today';

    return Card(
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: completedToday
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 22),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streakText · $todayText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete $name',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
