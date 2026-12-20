import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/habit_palette.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_badge.dart';

class InsightsScreen extends StatelessWidget {
  final HabitStore store;
  final VoidCallback onAddHabit;

  const InsightsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final text = Theme.of(context).textTheme;
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Progress'),
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                child: habits.isEmpty
                    ? EmptyHabitState(
                        icon: Icons.insights_rounded,
                        title: 'Progress grows here',
                        message:
                            'Add your first habit and every check-in will start shaping your weekly rhythm.',
                        actionLabel: 'Add habit',
                        onAction: onAddHabit,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _WeekOverviewCard(store: store),
                          const SizedBox(height: 14),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: _StreakStatCard(store: store)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _PerfectDaysStatCard(store: store),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          _RhythmCard(store: store),
                          const SizedBox(height: 28),
                          Text(
                            'Habit by habit',
                            style: text.titleLarge?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Check-ins over the last 7 days',
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final habit in habits)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _HabitBreakdownCard(
                                habit: habit,
                                store: store,
                              ),
                            ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: onAddHabit,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add another habit'),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekOverviewCard extends StatelessWidget {
  final HabitStore store;

  const _WeekOverviewCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final days = store.lastDays(7);
    final percent = (store.weekRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'This week',
                    style: text.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${store.weekCompleted} of ${store.weekTotal} check-ins',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                '$percent%',
                style: text.displaySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: store.weekRate),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _WeekBar(
                      snapshot: days[i],
                      isToday: i == days.length - 1,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Each bar is one day. Today is marked with a dot.',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  final DaySnapshot snapshot;
  final bool isToday;

  const _WeekBar({required this.snapshot, required this.isToday});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ratio = snapshot.ratio;
    final fill = ratio <= 0 ? 0.05 : ratio;
    final barColor = ratio <= 0 ? scheme.outlineVariant : scheme.primary;
    final percent = (ratio * 100).round();

    return Semantics(
      label:
          '${formatLongDate(snapshot.date)}: ${snapshot.completed} of ${snapshot.total} habits complete, $percent percent${isToday ? ', today' : ''}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: 22,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FractionallySizedBox(
                  heightFactor: fill,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayInitial(snapshot.date),
              style: text.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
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

class _StreakStatCard extends StatelessWidget {
  final HabitStore store;

  const _StreakStatCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final leader = store.leadingHabit;
    final streak = leader == null ? 0 : store.streakFor(leader);
    final caption =
        streak > 0 && leader != null ? leader.title : 'Check in today to begin';

    return _StatCard(
      icon: Icons.local_fire_department_rounded,
      iconBackground: scheme.tertiaryContainer,
      iconColor: scheme.onTertiaryContainer,
      value: '$streak ${streak == 1 ? 'day' : 'days'}',
      label: 'Best streak',
      caption: caption,
    );
  }
}

class _PerfectDaysStatCard extends StatelessWidget {
  final HabitStore store;

  const _PerfectDaysStatCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final perfect = store.perfectDaysThisWeek;

    return _StatCard(
      icon: Icons.verified_rounded,
      iconBackground: scheme.primaryContainer,
      iconColor: scheme.onPrimaryContainer,
      value: '$perfect of 7',
      label: 'Perfect days',
      caption: perfect == 0
          ? 'Finish all habits in one day'
          : 'All habits completed',
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String value;
  final String label;
  final String caption;

  const _StatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: text.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: text.labelLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  final HabitStore store;

  const _RhythmCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final days = store.lastDays(28);
    final perfect = days.where((day) => day.isPerfect).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '28-day rhythm',
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$perfect perfect ${perfect == 1 ? 'day' : 'days'}',
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Each square is one day, from four weeks ago to today.',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              final day = days[index];
              final ratio = day.ratio;
              final isToday = index == days.length - 1;
              final percent = (ratio * 100).round();
              final Color cellColor;
              if (ratio <= 0) {
                cellColor = scheme.surfaceContainerHighest;
              } else {
                cellColor = Color.lerp(
                  scheme.primary.withValues(alpha: 0.28),
                  scheme.primary,
                  ratio,
                )!;
              }

              return Semantics(
                label:
                    '${formatShortDate(day.date)}: ${day.completed} of ${day.total} habits, $percent percent${day.isPerfect ? ', all habits complete' : ''}${isToday ? ', today' : ''}',
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: isToday ? scheme.onSurface : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: day.isPerfect
                      ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: scheme.onPrimary,
                        )
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Less',
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              for (final alpha in const [0.0, 0.3, 0.55, 0.8, 1.0])
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: alpha == 0
                          ? scheme.surfaceContainerHighest
                          : scheme.primary.withValues(alpha: alpha),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Text(
                'More',
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  final Habit habit;
  final HabitStore store;

  const _HabitBreakdownCard({required this.habit, required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final accent = HabitPalette.accentFor(context, habit.colorIndex);
    final done = store.weekCompletionsFor(habit);
    final percent = (done / 7 * 100).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          HabitBadge(icon: habit.icon, colorIndex: habit.colorIndex, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        habit.title,
                        style: text.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percent%',
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: '$done of 7 days this week',
                  child: ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: done / 7,
                        minHeight: 7,
                        backgroundColor: accent.withValues(alpha: 0.16),
                        color: accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$done of 7 days this week',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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
