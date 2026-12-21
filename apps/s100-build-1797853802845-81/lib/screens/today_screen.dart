import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dates.dart';
import '../habit_store.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/app_bar_add_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(Habit habit) {
    HapticFeedback.selectionClick();
    store.toggle(habit);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = store.today;
    final List<Habit> habits = store.habits;
    final int done = store.doneToday;
    final int total = habits.length;
    final int remaining = total - done;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Stress 81'),
              actionsPadding: const EdgeInsetsDirectional.only(end: 12),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  AppBarAddButton(
                    key: const Key('today-add-button'),
                    onPressed: () => showHabitEditor(context, store),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Start your daily checklist',
                    message:
                        'Add one small habit you can check off each day. Keep it '
                        'easy enough to repeat.',
                    actionLabel: 'Add your first habit',
                    onAction: () {
                      HapticFeedback.mediumImpact();
                      showHabitEditor(context, store);
                    },
                  ),
                ),
              )
            else ...<Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          greetingFor(store.now),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatLongDate(today),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: TodayProgressCard(done: done, total: total),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: _ChecklistHeader(
                    remaining: remaining,
                    allDone: remaining == 0 && total > 0,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: habits.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Habit habit = habits[index];
                    return HabitTile(
                      key: ValueKey<String>('habit-${habit.id}'),
                      habit: habit,
                      done: store.isDoneByToday(habit),
                      streak: store.currentStreak(habit),
                      onToggle: () => _toggle(habit),
                    );
                  },
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.remaining, required this.allDone});

  final int remaining;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = context.semanticColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Daily checklist',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (allDone)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: semantic.successContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: semantic.onSuccessContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  'All done',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: semantic.onSuccessContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else
          Text(
            '$remaining left',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
            ),
          ),
      ],
    );
  }
}

class TodayProgressCard extends StatelessWidget {
  const TodayProgressCard({
    super.key,
    required this.done,
    required this.total,
  });

  final int done;
  final int total;

  String get _title {
    if (total > 0 && done == total) {
      return 'All done for today';
    }
    final String noun = total == 1 ? 'habit' : 'habits';
    return '$done of $total $noun done';
  }

  String get _message {
    final int remaining = total - done;
    if (remaining <= 0) {
      return 'Every habit is checked off. Enjoy the rest of your day.';
    }
    if (done == 0) {
      return 'Pick one easy win to get started.';
    }
    if (remaining == 1) {
      return 'Just one more to finish strong.';
    }
    return '$remaining to go. Keep the momentum going.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = context.semanticColors;
    final double progress = total == 0 ? 0 : done / total;
    final bool allDone = total > 0 && done == total;

    final Color background =
        allDone ? semantic.successContainer : scheme.surfaceContainerHigh;
    final Color foreground =
        allDone ? semantic.onSuccessContainer : scheme.onSurface;
    final Color muted =
        allDone ? semantic.onSuccessContainer : scheme.onSurfaceVariant;
    final Color accent = allDone ? semantic.success : scheme.primary;
    final Color track = allDone
        ? semantic.onSuccessContainer.withValues(alpha: 0.18)
        : scheme.outlineVariant;

    return Semantics(
      container: true,
      label: 'Today\'s progress. $_title. $_message',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (
                          BuildContext context,
                          double value,
                          Widget? child,
                        ) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            color: accent,
                            backgroundColor: track,
                          );
                        },
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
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
