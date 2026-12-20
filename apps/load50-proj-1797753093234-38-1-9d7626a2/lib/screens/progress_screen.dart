import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

const List<String> _shortWeekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

const List<String> _longWeekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final habits = store.habits;
        final today = store.today;
        final days = [
          for (var offset = 6; offset >= 0; offset--)
            Habit.addDays(today, -offset),
        ];
        final completed = days.fold<int>(
          0,
          (sum, day) => sum + store.completedCount(day),
        );
        final possible = days.fold<int>(
          0,
          (sum, day) => sum + store.activeCountOn(day),
        );
        final rate = possible == 0 ? 0.0 : completed / possible;
        final topStreak = store.topStreak(today);
        final perfectDays = store.perfectDaysBetween(days.first, days.last);

        final children = <Widget>[
          Text(
            'Your week at a glance',
            style: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'A calm look at the rhythm you are building.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
        ];

        if (habits.isEmpty) {
          children.add(
            EmptyState(
              icon: Icons.insights_rounded,
              title: 'Nothing to chart yet',
              message:
                  'Add a daily habit and your weekly progress will grow here.',
              actionLabel: 'Add a habit',
              onAction: onAddHabit,
            ),
          );
        } else {
          children.addAll([
            _WeekCard(
              store: store,
              days: days,
              completed: completed,
              possible: possible,
              rate: rate,
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.local_fire_department_rounded,
                      iconBackground: scheme.primaryContainer,
                      iconColor: scheme.onPrimaryContainer,
                      value: '$topStreak ${topStreak == 1 ? 'day' : 'days'}',
                      label: 'Best streak',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.verified_rounded,
                      iconBackground: scheme.tertiaryContainer,
                      iconColor: scheme.onTertiaryContainer,
                      value: '$perfectDays',
                      label: 'Perfect days',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Habit consistency',
              style: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              'One dot per day. A check means you checked in.',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (final habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitConsistencyCard(habit: habit, days: days),
              ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onGoToToday,
                icon: const Icon(Icons.today_rounded),
                label: const Text("Check in for today"),
              ),
            ),
          ]);
        }

        children.add(const SizedBox(height: 16));

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: [
            const SliverAppBar.large(pinned: true, title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(delegate: SliverChildListDelegate(children)),
            ),
          ],
        );
      },
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.store,
    required this.days,
    required this.completed,
    required this.possible,
    required this.rate,
  });

  final HabitStore store;
  final List<DateTime> days;
  final int completed;
  final int possible;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final percent = (rate.clamp(0.0, 1.0) * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This week',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed of $possible check-ins',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '$percent%',
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 184,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      store: store,
                      day: day,
                      isToday: day == store.today,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.store,
    required this.day,
    required this.isToday,
  });

  final HabitStore store;
  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = store.activeCountOn(day);
    final done = store.completedCount(day);
    final fraction = active == 0 ? 0.0 : done / active;
    final barHeight = 10 + 72 * fraction;
    final Color barColor;
    if (done == 0) {
      barColor = isToday
          ? scheme.primary.withValues(alpha: 0.28)
          : scheme.surfaceContainerHighest;
    } else {
      barColor =
          isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.58);
    }
    final weekday = _shortWeekdays[day.weekday - 1];
    final weekdayLong = _longWeekdays[day.weekday - 1];

    return Semantics(
      container: true,
      label: '$weekdayLong: $done of $active habits complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$done',
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 24,
              height: barHeight,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(9),
                  bottom: Radius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekday,
              style: textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? scheme.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBackground,
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitConsistencyCard extends StatelessWidget {
  const _HabitConsistencyCard({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeDays = days.where(habit.isActiveOn).toList();
    final doneDays = activeDays.where(habit.isDoneOn).length;
    final percent =
        activeDays.isEmpty ? 0 : ((doneDays / activeDays.length) * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: habit.color.withValues(alpha: 0.14),
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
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
                      activeDays.isEmpty
                          ? 'Not active yet'
                          : '$doneDays of ${activeDays.length} days',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _HabitDayDot(habit: habit, day: day),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitDayDot extends StatelessWidget {
  const _HabitDayDot({required this.habit, required this.day});

  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = habit.isActiveOn(day);
    final done = active && habit.isDoneOn(day);
    final weekday = _shortWeekdays[day.weekday - 1];
    final weekdayLong = _longWeekdays[day.weekday - 1];
    final status = !active
        ? 'not tracked'
        : done
            ? 'done'
            : 'not done';
    final outlineColor = done
        ? habit.color
        : active
            ? scheme.outline
            : scheme.outlineVariant.withValues(alpha: 0.4);

    return Semantics(
      label: '$weekdayLong: $status',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Text(
              weekday,
              style: textTheme.labelSmall?.copyWith(
                color: done ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: done ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? habit.color : Colors.transparent,
                border: Border.all(color: outlineColor, width: 1.5),
              ),
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
