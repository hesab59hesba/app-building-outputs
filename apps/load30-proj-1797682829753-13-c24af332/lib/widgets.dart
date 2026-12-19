import 'package:flutter/material.dart';

import 'habit.dart';
import 'theme.dart';

Color habitAccent(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return Color.lerp(color, Colors.white, 0.42)!;
  }
  return color;
}

String streakLabel(int streak, {required bool doneToday}) {
  if (streak == 0) {
    return doneToday ? 'Done today' : 'Start a streak today';
  }
  final String days = streak == 1 ? '1 day' : '$streak days';
  return doneToday ? '$days streak, done today' : '$days streak';
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (trailing != null)
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              trailing!,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.day,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime day;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDone = habit.isDoneOn(day);
    final Color accent = habitAccent(context, habit.color);
    final int streak = habit.currentStreak(day);
    final String streakText = streakLabel(streak, doneToday: isDone);

    return Semantics(
      button: true,
      checked: isDone,
      excludeSemantics: true,
      label: '${habit.name}, ${isDone ? 'done' : 'not done'}, $streakText',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: isDone
              ? Color.alphaBlend(
                  accent.withValues(alpha: 0.10),
                  scheme.surfaceContainerHigh,
                )
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDone ? 0.22 : 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(habit.icon, color: accent, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          streakText,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDone
                                ? context.appColors.success
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                isDone ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: isDone ? scheme.primary : scheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: isDone
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('done'),
                              color: scheme.onPrimary,
                              size: 24,
                            )
                          : const SizedBox(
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

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: <Widget>[
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
