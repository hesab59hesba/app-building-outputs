import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_store.dart';
import '../utils/day.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.store});

  final HabitTrackerStore store;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.store.today;
  }

  DateTime _firstAllowedDate(DateTime today) => addDays(today, -365);

  DateTime _effectiveDate(DateTime today) {
    if (_selectedDate.isAfter(today)) return today;
    return _selectedDate;
  }

  void _shiftDay(int delta) {
    final today = widget.store.today;
    final next = addDays(_effectiveDate(today), delta);
    if (next.isAfter(today) || next.isBefore(_firstAllowedDate(today))) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = next);
  }

  Future<void> _pickDate() async {
    final today = widget.store.today;
    final firstDate = _firstAllowedDate(today);
    final current = _effectiveDate(today);
    final initialDate = current.isBefore(firstDate) ? firstDate : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: today,
      helpText: 'Choose a day',
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = dateOnly(picked));
  }

  Future<void> _openAddHabit() {
    return showHabitEditorSheet(context, store: widget.store);
  }

  void _toggleHabit(Habit habit, DateTime date, int total, bool isToday) {
    final nowDone = widget.store.toggle(habit.id, date);
    if (!nowDone) {
      HapticFeedback.selectionClick();
      return;
    }

    final allDone =
        total > 0 && widget.store.completedCountOn(date) == total && isToday;
    if (allDone) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('All $total done. Enjoy the win.')),
        );
    } else {
      HapticFeedback.selectionClick();
    }
  }

  String _statusFor({
    required Habit habit,
    required DateTime date,
    required bool done,
    required bool isToday,
  }) {
    final streak = widget.store.currentStreak(habit, asOf: date);
    if (!isToday) {
      if (!done) return 'Not checked in';
      return streak > 1 ? 'Done, $streak day streak' : 'Done';
    }
    if (done) {
      return streak > 1 ? 'Done, $streak day streak' : 'Done for today';
    }
    if (streak > 0) {
      return 'Keep your $streak day streak going';
    }
    return 'Tap to check in';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final today = widget.store.today;
        final selected = _effectiveDate(today);
        final isToday = isSameDay(selected, today);
        final firstDate = _firstAllowedDate(today);
        final activeHabits = widget.store.habitsActiveOn(selected);
        final total = activeHabits.length;
        final completed = widget.store.completedCountOn(selected);
        final fraction = total == 0 ? 0.0 : completed / total;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              backgroundColor: scheme.surface,
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _DateSwitcher(
                    label: relativeDayLabel(selected, today),
                    canGoBack: selected.isAfter(firstDate),
                    canGoForward: !isToday,
                    onPrevious: () => _shiftDay(-1),
                    onNext: () => _shiftDay(1),
                    onPickDate: _pickDate,
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(
                    completed: completed,
                    total: total,
                    fraction: fraction,
                    isToday: isToday,
                  ),
                  const SizedBox(height: 24),
                  if (activeHabits.isNotEmpty) ...[
                    Text(
                      'Daily checklist',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: scheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed of $total done',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < activeHabits.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final habit = activeHabits[i];
                          final done =
                              widget.store.isCompletedOn(habit.id, selected);
                          return HabitChecklistTile(
                            habit: habit,
                            done: done,
                            status: _statusFor(
                              habit: habit,
                              date: selected,
                              done: done,
                              isToday: isToday,
                            ),
                            onToggle: () =>
                                _toggleHabit(habit, selected, total, isToday),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _openAddHabit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 24),
                    if (isToday)
                      EmptyState(
                        icon: Icons.eco_outlined,
                        title: 'A fresh start',
                        message:
                            'Add a habit you can finish today. Small steps count.',
                        actionLabel: 'Add your first habit',
                        onAction: _openAddHabit,
                      )
                    else
                      EmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'Nothing planned yet',
                        message: 'No habits were active on this day.',
                        actionLabel: 'Back to today',
                        actionIcon: Icons.today_rounded,
                        onAction: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedDate = today);
                        },
                      ),
                  ],
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DateSwitcher extends StatelessWidget {
  const _DateSwitcher({
    required this.label,
    required this.canGoBack,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
    required this.onPickDate,
  });

  final String label;
  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        IconButton(
          onPressed: canGoBack ? onPrevious : null,
          tooltip: 'Previous day',
          iconSize: 28,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Center(
            child: TextButton(
              onPressed: onPickDate,
              style: TextButton.styleFrom(
                foregroundColor: scheme.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(48, 48),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: canGoForward ? onNext : null,
          tooltip: 'Next day',
          iconSize: 28,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.fraction,
    required this.isToday,
  });

  final int completed;
  final int total;
  final double fraction;
  final bool isToday;

  String get _message {
    if (total == 0) return 'Add a habit to begin.';
    if (completed == total) return 'All done. Enjoy the win.';
    if (completed == 0) return 'Pick one small win to start.';
    final left = total - completed;
    return left == 1
        ? 'One to go. One at a time.'
        : '$left to go. One at a time.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percentText = '${(fraction * 100).round()}%';
    final onContainer = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? 'Daily progress' : 'Progress for this day',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: onContainer.withValues(alpha: 0.82),
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completed of $total',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onContainer.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Semantics(
            label: total == 0
                ? 'No habits to complete yet'
                : '$completed of $total habits done, $percentText',
            excludeSemantics: true,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: fraction,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      color: scheme.primary,
                      backgroundColor: scheme.primary.withValues(alpha: 0.16),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        percentText,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
