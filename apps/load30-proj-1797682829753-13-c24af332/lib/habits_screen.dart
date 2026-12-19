import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmRemove(BuildContext context, Habit habit) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove habit?'),
          content: Text('${habit.name} and its history will be removed.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.deleteHabit(habit.id);
    messenger.showSnackBar(
      SnackBar(content: Text('${habit.name} removed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime today = dayOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: <Widget>[
            Text(
              'Keep the list short. A few habits done daily beat many done rarely.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (store.isEmpty)
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Your list is empty',
                message:
                    'Add a habit you can finish in a few minutes each day.',
                actionLabel: 'Add habit',
                onAction: () {
                  showAddHabitSheet(context, store);
                },
              )
            else ...<Widget>[
              for (final Habit habit in store.habits)
                _HabitManageCard(
                  habit: habit,
                  today: today,
                  onRemove: () {
                    _confirmRemove(context, habit);
                  },
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    showAddHabitSheet(context, store);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.onRemove,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = habitAccent(context, habit.color);
    final int streak = habit.currentStreak(today);
    final int total = habit.totalCompletions;
    final String streakText = streak == 0
        ? 'No streak yet'
        : (streak == 1 ? '1 day streak' : '$streak day streak');
    final String totalText = total == 1 ? '1 check-in' : '$total check-ins';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(habit.icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$streakText  •  $totalText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove ${habit.name}',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
