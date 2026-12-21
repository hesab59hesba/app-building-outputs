import 'package:flutter/material.dart';

import '../models.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  String _streakLabel() {
    final String streakText = '$streak day${streak == 1 ? '' : 's'} streak';
    if (done) {
      return 'Done today · $streakText';
    }
    if (streak == 0) {
      return 'Not done yet · Start a streak today';
    }
    return streakText;
  }

  String _semanticLabel() {
    if (done) {
      return '${habit.name}. Done today. $streak day'
          '${streak == 1 ? '' : 's'} streak. Double tap to mark as not done.';
    }
    if (streak == 0) {
      return '${habit.name}. Not done yet. '
          'Double tap to mark as done.';
    }
    return '${habit.name}. Not done yet. $streak day'
        '${streak == 1 ? '' : 's'} streak. Double tap to mark as done.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return Semantics(
      button: true,
      toggled: done,
      label: _semanticLabel(),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color:
              done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: habit.tone.container(brightness),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      habit.icon,
                      size: 24,
                      color: habit.tone.onContainer(brightness),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.local_fire_department_rounded,
                                size: 16,
                                color: streak > 0
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _streakLabel(),
                                style: theme.textTheme.bodySmall?.copyWith(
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
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: done ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: done
                          ? null
                          : Border.all(color: scheme.outline, width: 2),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (
                        Widget child,
                        Animation<double> animation,
                      ) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('done'),
                              size: 24,
                              color: scheme.onPrimary,
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('todo'),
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
