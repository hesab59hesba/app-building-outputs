import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = DateTime.now();
        final habits = store.habits;
        final completed = store.completedToday(today);
        final total = habits.length;
        final progress = store.completionRate(today);
        final allDone = total > 0 && completed == total;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    MaterialLocalizations.of(context).formatFullDate(today),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(
                    completed: completed,
                    total: total,
                    progress: progress,
                    allDone: allDone,
                  ),
                  if (allDone) ...<Widget>[
                    const SizedBox(height: 12),
                    const _AllDoneBanner(),
                  ],
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_outlined,
                      title: 'Your checklist is a blank canvas',
                      message:
                          'Add one small habit to begin. You can always add more later.',
                      actionLabel: 'Create your first habit',
                      onAction: onAddHabit,
                    )
                  else
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  if (habits.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '$completed/$total',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitCheckTile(
                          habit: habit,
                          completed: habit.isCompletedOn(today),
                          streak: store.streakFor(habit, now: today),
                          onToggle: () {
                            if (habit.isCompletedOn(today)) {
                              HapticFeedback.selectionClick();
                            } else {
                              HapticFeedback.mediumImpact();
                            }
                            store.toggleCompletion(habit.id, today);
                          },
                        ),
                      ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int completed;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final percent = (progress * 100).round();
    final message = total == 0
        ? 'A tiny routine is a great place to start.'
        : allDone
        ? 'Every habit is checked off. Enjoy the win.'
        : '${total - completed} left today. Keep it gentle.';

    return Semantics(
      label: 'Daily progress. $completed of $total habits complete.',
      child: Card(
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily progress',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total == 0 ? 'No habits yet' : '$completed of $total',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox.square(
                dimension: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            color: foreground,
                            backgroundColor: foreground.withValues(alpha: 0.16),
                          );
                        },
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>() ?? AppColors.light;
    final scheme = theme.colorScheme;

    return Card(
      color: appColors.successContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.check_circle_outline_rounded,
              color: appColors.onSuccessContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'All done for today. Come back tomorrow to keep the streak alive.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: appColors.onSuccessContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.celebration_outlined,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
