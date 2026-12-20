import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'habit_visuals.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final detail = completed
        ? (streak > 0 ? 'Done today, ${streakLabel(streak)}' : 'Done today')
        : streakLabel(streak);

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}. $detail',
      child: Card(
        color: completed
            ? Color.alphaBlend(
                semantic.successContainer.withValues(alpha: 0.42),
                scheme.surfaceContainerLow,
              )
            : scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration: completed
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              completed
                                  ? Icons.check_circle_rounded
                                  : Icons.local_fire_department_rounded,
                              size: 16,
                              color: completed
                                  ? semantic.success
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                detail,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed
                          ? semantic.success
                          : Colors.transparent,
                      border: Border.all(
                        color: completed
                            ? semantic.success
                            : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<bool>(true),
                              size: 22,
                              color: semantic.onSuccess,
                            )
                          : const SizedBox(
                              key: ValueKey<bool>(false),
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
