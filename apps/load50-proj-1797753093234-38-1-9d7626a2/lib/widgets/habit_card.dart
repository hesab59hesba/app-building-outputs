import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final done = habit.isDoneOn(date);
    final streak = habit.currentStreak(date);
    final streakText = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';
    final subtitle = done
        ? 'Done today · $streakText'
        : streak == 0
            ? 'Tap to check in'
            : '$streakText · Tap to check in';

    return Semantics(
      button: true,
      checked: done,
      label:
          '${habit.title}. ${done ? 'Done' : 'Not done'} today. $streakText.',
      hint: 'Double tap to toggle',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: done
                ? Color.alphaBlend(
                    habit.color.withValues(alpha: 0.10),
                    scheme.surfaceContainerLow,
                  )
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done
                  ? habit.color.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
              width: done ? 1.5 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? habit.color : Colors.transparent,
                        border: Border.all(
                          color: done ? habit.color : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        child: done
                            ? const Icon(
                                Icons.check_rounded,
                                key: ValueKey<bool>(true),
                                size: 22,
                                color: Colors.white,
                              )
                            : const SizedBox.shrink(key: ValueKey<bool>(false)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: habit.color.withValues(alpha: 0.14),
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
