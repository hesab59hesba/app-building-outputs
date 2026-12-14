import 'package:flutter/material.dart';

import 'habit_store.dart';

const List<IconData> _kHabitIcons = <IconData>[
  Icons.water_drop_outlined,
  Icons.directions_run,
  Icons.menu_book_outlined,
  Icons.self_improvement,
  Icons.bedtime_outlined,
  Icons.fitness_center,
  Icons.restaurant_outlined,
  Icons.brush_outlined,
  Icons.spa_outlined,
  Icons.smoke_free,
  Icons.savings_outlined,
  Icons.phone_iphone,
];

const List<String> _kWeekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _kMonths = <String>[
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

String _formatToday() {
  final now = DateTime.now();
  return '${_kWeekdays[now.weekday - 1]}, ${_kMonths[now.month - 1]} ${now.day}';
}

enum _HabitAction { edit, delete }

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Habits'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () => _showAbout(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? _) {
          final List<Habit> habits = store.habits;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: <Widget>[
              _ProgressCard(store: store),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Text(
                    'Today\u2019s checklist',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${store.completedCount} of ${store.total} done',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (habits.isEmpty)
                _EmptyState(onAdd: () => _openEditor(context))
              else
                ...habits.map(
                  (Habit habit) => _HabitTile(
                    key: ValueKey<int>(habit.id),
                    habit: habit,
                    onToggle: () => _toggle(context, habit),
                    onAction: (_HabitAction action) =>
                        _handleAction(context, habit, action),
                  ),
                ),
              if (habits.isNotEmpty && store.allDone)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: _AllDoneBanner(),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }

  void _toggle(BuildContext context, Habit habit) {
    final bool wasDone = habit.completedToday;
    store.toggle(habit.id);
    if (!wasDone && store.allDone) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('All habits complete. Perfect day!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _handleAction(
    BuildContext context,
    Habit habit,
    _HabitAction action,
  ) {
    switch (action) {
      case _HabitAction.edit:
        _openEditor(context, existing: habit);
      case _HabitAction.delete:
        _delete(context, habit);
    }
  }

  void _delete(BuildContext context, Habit habit) {
    final int index = store.habits.indexOf(habit);
    store.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${habit.name}"'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  Future<void> _openEditor(BuildContext context, {Habit? existing}) async {
    final TextEditingController controller = TextEditingController(
      text: existing?.name ?? '',
    );
    IconData selectedIcon =
        existing?.icon ?? _kHabitIcons.first;
    final ({String name, IconData icon})? result =
        await showDialog<({String name, IconData icon})>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final bool canSubmit = controller.text.trim().isNotEmpty;
            return AlertDialog(
              title: Text(existing == null ? 'New habit' : 'Edit habit'),
              content: SizedBox(
                width: 340,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: controller,
                      autofocus: true,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Drink 8 glasses of water',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) {
                        if (controller.text.trim().isNotEmpty) {
                          Navigator.of(context).pop((
                            name: controller.text.trim(),
                            icon: selectedIcon,
                          ));
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Icon',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _kHabitIcons.map((IconData icon) {
                        final bool selected = icon == selectedIcon;
                        final ColorScheme scheme = Theme.of(context).colorScheme;
                        return InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => selectedIcon = icon),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? scheme.primaryContainer
                                  : scheme.surfaceContainerHighest,
                              border: Border.all(
                                color: selected
                                    ? scheme.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              icon,
                              size: 22,
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: canSubmit
                      ? () => Navigator.of(dialogContext).pop((
                            name: controller.text.trim(),
                            icon: selectedIcon,
                          ))
                      : null,
                  child: Text(existing == null ? 'Add habit' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    if (result == null) return;
    if (existing == null) {
      store.addHabit(result.name, result.icon);
    } else {
      store.updateHabit(
        existing.id,
        name: result.name,
        icon: result.icon,
      );
    }
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Daily Habits'),
        content: const Text(
          'A simple in-memory habit tracker. Check off habits each day to '
          'build a streak. Your data resets when the app restarts.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  String get _message {
    if (store.total == 0) return 'Add your first habit to get started.';
    if (store.allDone) return 'Perfect day! Every habit is done.';
    if (store.progress >= 0.5) return 'Great momentum, keep it going.';
    return 'Small steps build lasting streaks.';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int percent = (store.progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: store.progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        scheme.onPrimaryContainer.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
                Text(
                  '$percent%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatToday(),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _message,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${store.completedCount} of ${store.total} habits completed',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.8),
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

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onAction,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final ValueChanged<_HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = habit.completedToday;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: done ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: <Widget>[
                Checkbox(
                  value: done,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 2),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? scheme.primary.withValues(alpha: 0.16)
                        : scheme.surfaceContainerHighest,
                  ),
                  child: Icon(
                    habit.icon,
                    size: 22,
                    color: done ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                              color: done
                                  ? scheme.onPrimaryContainer
                                      .withValues(alpha: 0.7)
                                  : scheme.onSurface,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department,
                            size: 15,
                            color: habit.streak > 0
                                ? Colors.orange
                                : scheme.outline,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            habit.streak > 0
                                ? '${habit.streak} day streak'
                                : 'No streak yet',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'Habit options',
                  icon: Icon(
                    Icons.more_vert,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: onAction,
                  itemBuilder: (BuildContext context) =>
                      const <PopupMenuEntry<_HabitAction>>[
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.delete,
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.checklist_rtl, size: 52, color: scheme.primary),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Create a habit and start your daily checklist.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.emoji_events_outlined, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Checklist complete. Come back tomorrow to keep your streak!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
