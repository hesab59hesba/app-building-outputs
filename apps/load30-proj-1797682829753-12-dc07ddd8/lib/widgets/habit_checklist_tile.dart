import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/formatters.dart';
import 'habit_visuals.dart';

/// A single row in the daily checklist.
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final BorderRadius radius = BorderRadius.circular(18);

    final String streakText =
        streak > 0 ? '${streakCountLabel(streak)} streak' : '';
    final String semanticsLabel = <String>[
      habit.name,
      completed ? 'Done today' : 'Not done yet',
      if (streakText.isNotEmpty) streakText,
    ].join('. ');

    final Color background = completed
        ? Color.alphaBlend(
            scheme.primary
                .withValues(alpha: brightness == Brightness.dark ? 0.12 : 0.07),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return Semantics(
      button: true,
      label: semanticsLabel,
      onTap: onToggle,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: background,
            borderRadius: radius,
            border: Border.all(
              color: completed
                  ? scheme.primary.withValues(alpha: 0.38)
                  : scheme.outlineVariant.withValues(alpha: 0.55),
              width: completed ? 1.5 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onToggle,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                child: Row(
                  children: <Widget>[
                    HabitIconBadge(
                      icon: habit.icon,
                      color: habit.color,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              _StatusLabel(completed: completed),
                              if (streak > 0)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 16,
                                      color: flameColor(brightness),
                                    ),
                                    const SizedBox(width: 2),
                                    Flexible(
                                      child: Text(
                                        streakText,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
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
                      shape: const CircleBorder(),
                      side: BorderSide(color: scheme.outline, width: 2),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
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

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color color = completed ? scheme.primary : scheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          completed
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            completed ? 'Done today' : 'Not done yet',
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: completed ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
