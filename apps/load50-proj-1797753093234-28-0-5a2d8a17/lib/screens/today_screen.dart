import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';

class TodayScreen extends StatelessWidget {
  final HabitStore store;
  final VoidCallback onAddHabit;

  const TodayScreen({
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
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TodayHeader(date: store.today),
                    const SizedBox(height: 20),
                    if (habits.isEmpty)
                      EmptyHabitState(
                        icon: Icons.checklist_rounded,
                        title: 'Start with one small win',
                        message:
                            'Your daily checklist is empty. Add a habit you can finish in a few minutes.',
                        actionLabel: 'Add habit',
                        onAction: onAddHabit,
                      )
                    else ...[
                      _TodayHero(
                        done: store.completedToday,
                        total: habits.length,
                        progress: store.todayProgress,
                      ),
                      const SizedBox(height: 28),
                      _ChecklistHeading(
                        done: store.completedToday,
                        total: habits.length,
                      ),
                      const SizedBox(height: 12),
                      for (final part in DayPart.values)
                        if (store.habitsFor(part).isNotEmpty) ...[
                          _ChecklistSection(store: store, part: part),
                          const SizedBox(height: 14),
                        ],
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: onAddHabit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                    ],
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

class _TodayHeader extends StatelessWidget {
  final DateTime date;

  const _TodayHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'LOAD 28-0',
            style: text.labelSmall?.copyWith(
              color: scheme.onSecondaryContainer,
              letterSpacing: 0.9,
            ),
          ),
        ),
        Text(
          formatLongDate(date),
          style: text.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  final int done;
  final int total;
  final double progress;

  const _TodayHero({
    required this.done,
    required this.total,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final foreground = scheme.onPrimary;
    final percent = (progress * 100).round();

    final String message;
    if (progress >= 1) {
      message = 'All done. Enjoy your perfect day.';
    } else if (progress >= 0.5) {
      message = 'Almost there. One small step at a time.';
    } else if (progress > 0) {
      message = 'Nice start. Keep the momentum going.';
    } else {
      message = 'A fresh start. Pick one easy habit.';
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -46,
              right: -30,
              child: _Bubble(
                size: 150,
                color: foreground.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              bottom: -64,
              left: -36,
              child: _Bubble(
                size: 150,
                color: foreground.withValues(alpha: 0.06),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: foreground.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "TODAY'S PROGRESS",
                          style: text.labelSmall?.copyWith(
                            color: foreground.withValues(alpha: 0.9),
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      if (done == total)
                        Icon(Icons.verified_rounded,
                            size: 20, color: foreground),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$done of $total',
                              style: text.headlineMedium?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              done == total
                                  ? 'All habits complete'
                                  : 'habits done today',
                              style: text.bodyMedium?.copyWith(
                                color: foreground.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              message,
                              style: text.bodySmall?.copyWith(
                                color: foreground.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Semantics(
                        label: 'Daily progress',
                        value: '$done of $total habits done, $percent percent',
                        child: ExcludeSemantics(
                          child: SizedBox(
                            width: 82,
                            height: 82,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: 0,
                                    end: progress,
                                  ),
                                  duration: const Duration(milliseconds: 550),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) {
                                    return SizedBox.expand(
                                      child: CircularProgressIndicator(
                                        value: value,
                                        strokeWidth: 8,
                                        strokeCap: StrokeCap.round,
                                        backgroundColor: foreground.withValues(
                                          alpha: 0.2,
                                        ),
                                        color: foreground,
                                      ),
                                    );
                                  },
                                ),
                                Text(
                                  '$percent%',
                                  style: text.titleMedium?.copyWith(
                                    color: foreground,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            backgroundColor: foreground.withValues(alpha: 0.2),
                            color: foreground,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ChecklistHeading extends StatelessWidget {
  final int done;
  final int total;

  const _ChecklistHeading({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Daily checklist',
          style: text.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$done of $total done',
            style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _ChecklistSection extends StatelessWidget {
  final HabitStore store;
  final DayPart part;

  const _ChecklistSection({required this.store, required this.part});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final habits = store.habitsFor(part);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(part.icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                part.label,
                style: text.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < habits.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == habits.length - 1 ? 0 : 10),
            child: HabitChecklistTile(
              habit: habits[i],
              completed: habits[i].isCompletedOn(store.today),
              streak: store.streakFor(habits[i]),
              onToggle: () {
                HapticFeedback.selectionClick();
                store.toggleHabit(habits[i].id);
              },
            ),
          ),
      ],
    );
  }
}
