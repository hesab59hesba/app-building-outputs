import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';
import 'habit_badge.dart';

class HabitChecklistTile extends StatelessWidget {
  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final accent = HabitPalette.accentFor(context, habit.colorIndex);
    final streakLabel =
        streak > 0 ? '$streak-day streak' : 'Start a streak today';

    return Semantics(
      container: true,
      button: true,
      toggled: completed,
      excludeSemantics: true,
      label:
          '${habit.title}. ${completed ? 'Done today' : 'Not done today'}. $streakLabel.',
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color:
              completed ? scheme.surfaceContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  HabitBadge(
                    icon: habit.icon,
                    colorIndex: habit.colorIndex,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          habit.title,
                          style: text.titleMedium?.copyWith(
                            color: completed
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.local_fire_department_outlined,
                              size: 16,
                              color:
                                  streak > 0 ? accent : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streakLabel,
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: completed ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedScale(
                      scale: completed ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        Icons.check_rounded,
                        color: scheme.onPrimary,
                        size: 26,
                      ),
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
