import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'app_widgets.dart';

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
    final semantic = theme.semanticColors;
    final radius = BorderRadius.circular(20);
    final background =
        completed ? semantic.successContainer : scheme.surfaceContainerLow;
    final borderColor = completed
        ? semantic.success.withValues(alpha: 0.35)
        : scheme.outlineVariant.withValues(alpha: 0.6);
    final titleColor =
        completed ? semantic.onSuccessContainer : scheme.onSurface;
    final noteColor = completed
        ? semantic.onSuccessContainer.withValues(alpha: 0.84)
        : scheme.onSurfaceVariant;
    final metaColor =
        completed ? semantic.onSuccessContainer : scheme.onSurfaceVariant;

    final label = StringBuffer()
      ..write(habit.title)
      ..write(completed ? '. Done. ' : '. Not done. ')
      ..write(habit.repeatLabel)
      ..write('.');
    if (streak > 0) {
      label.write(' ${streakLabel(streak)}.');
    }

    return Semantics(
      container: true,
      button: true,
      toggled: completed,
      label: label.toString(),
      hint: completed
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: onToggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: radius,
          border: Border.all(color: borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  HabitGlyph(habit: habit, completed: completed),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w700,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                            decorationColor: titleColor,
                          ),
                        ),
                        if (habit.note.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            habit.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: noteColor,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            HabitMetaLabel(
                              icon: Icons.repeat_rounded,
                              label: habit.repeatLabel,
                              color: metaColor,
                            ),
                            if (streak > 0)
                              HabitMetaLabel(
                                icon: Icons.local_fire_department_outlined,
                                label: streakLabel(streak),
                                color: metaColor,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CompletionMark(completed: completed),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletionMark extends StatelessWidget {
  const _CompletionMark({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = Theme.of(context).semanticColors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: completed ? semantic.success : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: completed ? semantic.success : scheme.outline,
          width: 2.5,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: completed
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<bool>(true),
                color: semantic.onSuccess,
                size: 26,
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
    );
  }
}
