import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  String _greeting(DateTime now) {
    if (now.hour < 12) {
      return 'A gentle start to the day.';
    }
    if (now.hour < 18) {
      return 'Keep your day moving.';
    }
    return 'A calm finish to the day.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final now = DateTime.now();
          final habits = store.habits;
          final done = store.completedOn(now);

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: const Text('Today'),
                actions: [
                  IconButton(
                    tooltip: 'New habit',
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: CalmEmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A calmer day starts here',
                    message:
                        'Add a small habit you want to repeat, then check it off each day.',
                    actionLabel: 'Create your first habit',
                    onAction: () => showHabitEditor(context, store),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          formatFullDate(now),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _greeting(now),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _TodaySummary(store: store, now: now),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Daily checklist',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$done of ${habits.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: habits.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => HabitChecklistTile(
                      store: store,
                      habit: habits[index],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.store, required this.now});

  final HabitStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.habits.length;
    final done = store.completedOn(now);
    final progress = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;
    final bestStreak = store.longestCurrentStreak(now: now);

    final message = allDone
        ? 'Every habit checked. Enjoy the rest of your day.'
        : bestStreak > 0
            ? '$bestStreak day streak. Keep it going.'
            : 'One check at a time.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: allDone ? scheme.successContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: allDone
              ? scheme.success.withValues(alpha: 0.35)
              : scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: value,
                      strokeWidth: 8,
                      backgroundColor: allDone
                          ? scheme.success.withValues(alpha: 0.18)
                          : scheme.surfaceContainerHighest,
                      color: allDone ? scheme.success : scheme.primary,
                    ),
                    Center(
                      child: Text(
                        '${(value * 100).round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: allDone
                              ? scheme.onSuccessContainer
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone ? 'All done for today' : '$done of $total done',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: allDone ? scheme.onSuccessContainer : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: allDone
                        ? scheme.onSuccessContainer
                        : scheme.onSurfaceVariant,
                    height: 1.35,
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
