import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../util/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/week_strip.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime _selectedDate = todayOnly();

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final total = habits.length;
        final done = store.completedOn(_selectedDate);
        final progress = total == 0 ? 0.0 : done / total;
        final selectedIsToday = isSameDay(_selectedDate, todayOnly());

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              actions: [
                IconButton(
                  onPressed: () => showHabitEditor(context, store),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Add habit',
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _SummaryCard(
                    date: _selectedDate,
                    done: done,
                    total: total,
                    progress: progress,
                  ),
                  const SizedBox(height: 16),
                  WeekStrip(
                    store: store,
                    selectedDate: _selectedDate,
                    onSelected: (date) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedDate = date);
                    },
                  ),
                  const SizedBox(height: 24),
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: '🌱',
                      title: 'No habits yet',
                      message: 'Add one small habit and check it off each day. '
                          'Little steps add up.',
                      actionLabel: 'Add a habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            selectedIsToday
                                ? 'Daily checklist'
                                : 'Checklist for ${formatShortDate(_selectedDate)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CountBadge(done: done, total: total),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      selectedIsToday
                          ? 'Tap any habit to check it off.'
                          : 'You can still update past days.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitTile(
                          habit: habit,
                          done: habit.isDone(_selectedDate),
                          enabled: store.canToggle(_selectedDate),
                          onChanged: () {
                            HapticFeedback.lightImpact();
                            store.toggle(habit, _selectedDate);
                          },
                        ),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.date,
    required this.done,
    required this.total,
    required this.progress,
  });

  final DateTime date;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final allDone = total > 0 && done == total;

    final String headline;
    final String subtitle;
    if (total == 0) {
      headline = 'A fresh start';
      subtitle = 'Add a habit to begin your daily checklist.';
    } else if (allDone) {
      headline = 'All done. Nice work.';
      subtitle = 'Every habit is checked off for this day.';
    } else {
      headline = 'One check at a time.';
      subtitle = '$done of $total habits checked off.';
    }

    final onContainer = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatLongDate(date).toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: onContainer.withValues(alpha: 0.75),
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    headline,
                    style: textTheme.headlineSmall?.copyWith(
                      color: onContainer,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: textTheme.bodyMedium?.copyWith(
                      color: onContainer.withValues(alpha: 0.85),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ProgressRing(
              value: progress,
              size: 84,
              strokeWidth: 9,
              color: onContainer,
              trackColor: onContainer.withValues(alpha: 0.16),
              semanticLabel:
                  '${(progress * 100).round()} percent complete for ${formatLongDate(date)}',
              child: Text(
                '${(progress * 100).round()}%',
                style: textTheme.titleMedium?.copyWith(
                  color: onContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    final complete = total > 0 && done == total;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: complete ? semantic.successContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$done of $total',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: complete
                  ? semantic.onSuccessContainer
                  : scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
