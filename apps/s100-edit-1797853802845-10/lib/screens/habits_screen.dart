import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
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
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Your habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Keep the list short and kind.',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap a habit to edit it. Small daily actions add up.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (habits.isEmpty)
                    CalmEmptyState(
                      icon: Icons.checklist_rtl,
                      title: 'Nothing to track yet',
                      message: 'Add one small habit you can repeat each day.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitManageCard(habit: habit, store: store),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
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

enum _HabitMenuAction { edit, delete }

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-ins will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color tone = AppColors.habitTone(scheme, habit.toneIndex);
    final Color onTone = AppColors.habitOnTone(scheme, habit.toneIndex);
    final int streak = store.streakFor(habit);
    final int weekCount = store.weekCountFor(habit);
    final BorderRadius radius = BorderRadius.circular(20);
    final String streakText = streak == 0
        ? 'Start today'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => showHabitEditor(context, store, habit: habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
                child: Icon(habit.icon, color: onTone, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streakText  •  $weekCount of 7 this week',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (_HabitMenuAction action) {
                  if (action == _HabitMenuAction.edit) {
                    showHabitEditor(context, store, habit: habit);
                  } else {
                    _confirmDelete(context);
                  }
                },
                itemBuilder: (BuildContext context) {
                  return const <PopupMenuEntry<_HabitMenuAction>>[
                    PopupMenuItem<_HabitMenuAction>(
                      value: _HabitMenuAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitMenuAction>(
                      value: _HabitMenuAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 12),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
