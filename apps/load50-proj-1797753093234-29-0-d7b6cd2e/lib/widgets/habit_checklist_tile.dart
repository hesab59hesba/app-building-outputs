import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'habit_emoji_badge.dart';

/// A single tappable row in the daily checklist.
class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.done,
    required this.status,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final String status;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.07),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = done
        ? scheme.primary.withValues(alpha: 0.38)
        : scheme.outlineVariant.withValues(alpha: 0.6);

    return Semantics(
      button: true,
      toggled: done,
      label: habit.name,
      value: status,
      hint: done ? 'Double tap to mark as not done' : 'Double tap to check in',
      onTap: onToggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  HabitEmojiBadge(
                    emoji: habit.emoji,
                    colorValue: habit.colorValue,
                    size: 48,
                    radius: 16,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                done ? scheme.primary : scheme.onSurfaceVariant,
                            fontWeight:
                                done ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? habit.color : Colors.transparent,
                      border: Border.all(
                        color: done ? habit.color : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              key: ValueKey('checked'),
                              color: Colors.white,
                              size: 26,
                            )
                          : const SizedBox(key: ValueKey('unchecked')),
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
