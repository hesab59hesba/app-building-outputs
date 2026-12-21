import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = habit.isDone(today);
    final streak = habit.currentStreak(today);

    final String subtitle;
    final IconData statusIcon;
    if (done) {
      subtitle = streak == 1 ? '1-day streak' : '$streak-day streak';
      statusIcon = Icons.local_fire_department_rounded;
    } else if (streak > 0) {
      subtitle = 'Keep your streak alive';
      statusIcon = Icons.local_fire_department_outlined;
    } else {
      subtitle = 'Ready for today';
      statusIcon = Icons.radio_button_unchecked;
    }

    return Card(
      color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: done ? scheme.primary : scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  habit.icon,
                  color: done ? scheme.onPrimary : scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style:
                          text.titleMedium?.copyWith(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Icon(
                          statusIcon,
                          size: 16,
                          color:
                              done ? scheme.tertiary : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            subtitle,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Checkbox(
                value: done,
                onChanged: (_) => onToggle(),
                shape: const CircleBorder(),
                side: BorderSide(color: scheme.outline, width: 2),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
