import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color tone = AppColors.habitTone(scheme, habit.toneIndex);
    final Color onTone = AppColors.habitOnTone(scheme, habit.toneIndex);
    final BorderRadius radius = BorderRadius.circular(20);
    final String status = done ? 'Done today' : 'Tap to check in';
    final String streakText = streak == 0
        ? 'Start a streak'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $status. $streakText.',
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: radius,
                color: done
                    ? scheme.primaryContainer.withValues(alpha: 0.28)
                    : null,
                border: Border.all(
                  color: done
                      ? scheme.primary.withValues(alpha: 0.45)
                      : scheme.outlineVariant.withValues(alpha: 0.55),
                  width: done ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: done ? scheme.primary : tone,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      habit.icon,
                      color: done ? scheme.onPrimary : onTone,
                      size: 24,
                    ),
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
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$status  •  $streakText',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedScale(
                      scale: done ? 1 : 0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        Icons.check_rounded,
                        size: 24,
                        color: scheme.onPrimary,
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
