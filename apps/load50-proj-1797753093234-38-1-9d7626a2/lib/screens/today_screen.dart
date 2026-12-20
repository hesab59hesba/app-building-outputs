import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store, required this.onAddHabit});

  final HabitStore store;
  final VoidCallback onAddHabit;

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  String _formatDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final habits = store.habits;
        final today = store.today;
        final total = store.activeCountOn(today);
        final done = store.completedCount(today);
        final progress = store.progressFor(today);

        final children = <Widget>[
          Text(
            _greeting(),
            style: textTheme.headlineSmall?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            _formatDate(today),
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
        ];

        if (total == 0) {
          children.add(
            EmptyState(
              icon: Icons.add_task_rounded,
              title: 'A fresh start',
              message:
                  'Add your first daily habit and it will show up here as a simple checklist.',
              actionLabel: 'Add habit',
              onAction: onAddHabit,
            ),
          );
        } else {
          children.addAll([
            _DailyProgressCard(done: done, total: total, progress: progress),
            const SizedBox(height: 24),
            _ChecklistHeader(done: done, total: total),
            const SizedBox(height: 12),
            for (final habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HabitCard(
                  habit: habit,
                  date: today,
                  onToggle: () {
                    final wasDone = habit.isDoneOn(today);
                    HapticFeedback.selectionClick();
                    store.toggleHabit(habit.id);
                    if (!wasDone &&
                        total > 0 &&
                        store.completedCount(today) == total) {
                      HapticFeedback.mediumImpact();
                    }
                  },
                ),
              ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ]);
        }

        children.add(const SizedBox(height: 16));

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            const SliverAppBar.large(pinned: true, title: Text('Today')),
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

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final remaining = total - done;
    final percent = (progress.clamp(0.0, 1.0) * 100).round();

    final String message;
    if (done == total) {
      message = 'Every habit is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'One small check is all it takes to start.';
    } else if (progress >= 0.5) {
      message = '$remaining to go. More than halfway there.';
    } else {
      message = '$remaining to go. Keep the rhythm steady.';
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label:
          'Daily progress. $done of $total habits complete. $percent percent.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily progress',
                      style: textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$done of $total done',
                      style: textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(value: progress),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final remaining = total - done;
    final complete = total > 0 && remaining == 0;

    return Row(
      children: [
        Expanded(
          child: Text(
            "Today's checklist",
            style: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: complete
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            complete ? 'Complete' : '$remaining left',
            style: textTheme.labelMedium?.copyWith(
              color: complete
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
