import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final today = store.today;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Stress 30'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  IconButton(
                    tooltip: 'Add a habit',
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                const SizedBox(width: 8),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  _TodayHero(
                    greeting: greetingFor(store.now),
                    today: today,
                    dayNumber: store.challengeDay,
                    done: store.doneToday,
                    total: store.totalToday,
                    allDone: store.allDone,
                    onCompleteAll: () {
                      HapticFeedback.mediumImpact();
                      store.completeAll();
                    },
                  ),
                  const SizedBox(height: 24),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_outlined,
                      title: 'A fresh start',
                      message:
                          'Add one small habit and it will appear on your daily checklist.',
                      actionLabel: 'Add a habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    _SectionHeader(
                      title: "Today's checklist",
                      trailing:
                          '${store.doneToday} of ${store.totalToday} done',
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < habits.length; i += 1) ...<Widget>[
                      HabitTile(
                        habit: habits[i],
                        today: today,
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggleHabit(habits[i].id);
                        },
                      ),
                      if (i != habits.length - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 20),
                    const _CalmNote(),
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

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.greeting,
    required this.today,
    required this.dayNumber,
    required this.done,
    required this.total,
    required this.allDone,
    required this.onCompleteAll,
  });

  final String greeting;
  final DateTime today;
  final int dayNumber;
  final int done;
  final int total;
  final bool allDone;
  final VoidCallback onCompleteAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final progress = total == 0 ? 0.0 : done / total;

    final String message;
    if (total == 0) {
      message = 'Add a small habit and your daily checklist will appear here.';
    } else if (allDone) {
      message = 'Everything is checked off. Take a moment to enjoy the calm.';
    } else {
      message = 'You have checked in $done of $total habits today.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      greeting,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatLongDate(today),
                      style: text.bodyMedium?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.82),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Day $dayNumber of 30',
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              if (total > 0)
                ProgressRing(
                  progress: progress,
                  size: 92,
                  strokeWidth: 10,
                  color: scheme.primary,
                  trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
                  center: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        '$done/$total',
                        style: text.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.spa_outlined,
                    size: 32,
                    color: scheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: text.bodyLarge?.copyWith(color: scheme.onPrimaryContainer),
          ),
          if (total > 0) ...<Widget>[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: allDone ? null : onCompleteAll,
                icon: Icon(
                  allDone ? Icons.check_circle_rounded : Icons.done_all_rounded,
                ),
                label: Text(allDone ? 'All done for today' : 'Complete all'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        Text(
          title,
          style: text.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _CalmNote extends StatelessWidget {
  const _CalmNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.eco_outlined, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Small steps add up. One check at a time is enough.',
              style: text.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
