import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  String get _streakText {
    if (completed) {
      return streak > 1 ? 'Done today · $streak day streak' : 'Done today';
    }
    if (streak > 0) {
      return '$streak day streak · keep it going';
    }
    return 'Ready when you are';
  }

  String get _semanticStreak {
    if (streak == 1) {
      return '1 day streak';
    }
    return '$streak day streak';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color titleColor =
        completed ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color subtitleColor =
        completed ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      button: true,
      toggled: completed,
      label:
          '${habit.name}. ${completed ? 'Completed today' : 'Not completed today'}. $_semanticStreak.',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: Material(
          color:
              completed ? scheme.primaryContainer : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: completed
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.5),
              width: completed ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: completed
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24, height: 1.1),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: text.titleMedium?.copyWith(
                            color: titleColor,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                            decorationColor: titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: <Widget>[
                            if (streak > 0) ...<Widget>[
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 16,
                                color: subtitleColor,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                _streakText,
                                style: text.bodySmall?.copyWith(
                                  color: subtitleColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Checkbox(
                    value: completed,
                    onChanged: (_) => onToggle(),
                    side: BorderSide(
                      color: completed ? scheme.primary : scheme.outline,
                      width: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
