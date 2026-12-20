import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _resetToday(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.restart_alt_rounded,
      title: "Reset today's checklist?",
      message:
          'This unchecks every habit for today. Past days stay as they are.',
      confirmLabel: 'Reset',
      cancelLabel: 'Keep checks',
    );
    if (!confirmed) return;

    HapticFeedback.mediumImpact();
    store.resetDay();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Today's checklist is fresh again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return CustomScrollView(
          primary: false,
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              actions: [
                if (habits.isNotEmpty)
                  IconButton(
                    tooltip: "Reset today's checklist",
                    onPressed: () => _resetToday(context),
                    icon: const Icon(Icons.restart_alt_rounded),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your checklist is empty',
                  message:
                      'Add one small habit and check it off each day. That is all it takes to begin.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitEditor(context, store: store),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _TodaySummary(store: store),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${store.todayDone} of ${store.todayTotal} done',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: habits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    final done = habit.isDone(store.today);
                    final streak = store.currentStreak(habit);
                    final subtitle = done
                        ? 'Done today · ${streakLabel(streak)}'
                        : streak > 0
                            ? streakLabel(streak)
                            : 'Start a streak today';
                    return HabitTile(
                      name: habit.name,
                      emoji: habit.emoji,
                      colorIndex: habit.colorIndex,
                      done: done,
                      subtitle: subtitle,
                      onToggle: () {
                        HapticFeedback.selectionClick();
                        store.toggle(habit);
                      },
                    );
                  },
                ),
              ),
              if (store.allDoneToday)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _AllDoneBanner(),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ],
        );
      },
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final done = store.todayDone;
    final total = store.todayTotal;
    final allDone = store.allDoneToday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${greetingForHour(store.now.hour)} · ${formatCompactDate(store.today)}',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                allDone ? 'A full checklist. Lovely.' : 'One check at a time.',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              ProgressRing(
                value: store.completionFor(store.today),
                semanticLabel: "Today's checklist progress",
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$done of $total done',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      allDone
                          ? 'All habits checked. See you tomorrow.'
                          : 'Check off each habit as you go. Small steps add up.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => showHabitEditor(context, store: store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add a habit'),
        ),
      ],
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.successContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.celebration_rounded, color: scheme.onSuccessContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All done for today. Rest easy.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSuccessContainer,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
