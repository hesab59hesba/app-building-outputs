import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import 'habit_emoji_badge.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(today);
    final streak = habit.currentStreak(today);
    final streakText = streak == 0 ? 'Ready when you are' : streakLabel(streak);
    final detail = done
        ? (streak > 0 ? 'Done today, $streakText' : 'Done today')
        : streakText;
    final accent = AppPalette.habitAccent(context, habit.colorIndex);

    return Semantics(
      container: true,
      button: true,
      checked: done,
      label:
          '${habit.name}. ${done ? 'Completed today' : 'Not completed today'}. $detail.',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: done
                ? scheme.surfaceContainerHighest
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: <Widget>[
                    HabitEmojiBadge(
                      emoji: habit.emoji,
                      colorIndex: habit.colorIndex,
                      muted: done,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: done
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                              fontWeight: FontWeight.w600,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Icon(
                                  done
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.local_fire_department_outlined,
                                  size: 16,
                                  color: done
                                      ? scheme.primary
                                      : streak > 0
                                          ? accent
                                          : scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  detail,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: done,
                      onChanged: (_) => onToggle(),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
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
