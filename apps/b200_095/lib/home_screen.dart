import 'package:flutter/material.dart';

import 'add_exercise_sheet.dart';
import 'formatting.dart';
import 'models.dart';
import 'store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  WorkoutStore get _store => widget.store;

  void _openAddExercise() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AddExerciseSheet(store: _store),
    );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content:
            const Text('This removes every exercise in the current workout.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      _store.clearWorkout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              if (_index == 0 && !_store.isEmpty)
                IconButton(
                  tooltip: 'Clear workout',
                  onPressed: _confirmClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: SafeArea(
            child: IndexedStack(
              index: _index,
              children: [
                _WorkoutTab(
                  store: _store,
                  onAddExercise: _openAddExercise,
                ),
                _HistoryTab(store: _store),
              ],
            ),
          ),
          floatingActionButton: _index == 0
              ? FloatingActionButton.extended(
                  onPressed: _openAddExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('Add exercise'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.fitness_center),
                label: 'Workout',
              ),
              NavigationDestination(
                icon: Icon(Icons.history),
                label: 'History',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkoutTab extends StatelessWidget {
  const _WorkoutTab({required this.store, required this.onAddExercise});

  final WorkoutStore store;
  final VoidCallback onAddExercise;

  void _finishWorkout(BuildContext context) {
    final exerciseCount = store.exercises.length;
    final completedSets = store.completedSets;
    final volume = store.volume;
    store.finishWorkout();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Workout saved - $exerciseCount exercises, '
          '$completedSets sets, ${formatNumber(volume)} kg',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (store.isEmpty) {
      return _EmptyState(
        icon: Icons.fitness_center,
        title: 'No exercises yet',
        message: 'Add your first exercise to start logging sets and reps.',
        actionLabel: 'Add exercise',
        onAction: onAddExercise,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _SummaryCard(store: store),
        const SizedBox(height: 16),
        for (final exercise in store.exercises) ...[
          _ExerciseCard(store: store, exercise: exercise),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed:
              store.hasCompletedSets ? () => _finishWorkout(context) : null,
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Finish workout'),
        ),
        if (!store.hasCompletedSets) ...[
          const SizedBox(height: 8),
          Text(
            'Tap a set chip to mark it complete before finishing.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        store.totalSets == 0 ? 0.0 : store.completedSets / store.totalSets;
    final foreground = theme.colorScheme.onPrimaryContainer;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's workout",
              style: theme.textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Stat(
                  label: 'Exercises',
                  value: '${store.exercises.length}',
                  color: foreground,
                ),
                _Stat(
                  label: 'Sets',
                  value: '${store.completedSets}/${store.totalSets}',
                  color: foreground,
                ),
                _Stat(
                  label: 'Volume',
                  value: '${formatNumber(store.volume)} kg',
                  color: foreground,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surface.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.store, required this.exercise});

  final WorkoutStore store;
  final Exercise exercise;

  String _setLabel(ExerciseSet set) =>
      '${set.reps} x ${formatWeight(set.weight)}';

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete exercise?'),
        content: Text('Remove "${exercise.name}" from this workout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      store.removeExercise(exercise.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercise.totalSets} sets - '
                          '${exercise.repsLabel} reps',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (value) {
                    if (value == 'add') {
                      store.addSet(exercise.id);
                    } else if (value == 'remove') {
                      store.removeLastSet(exercise.id);
                    } else if (value == 'delete') {
                      _confirmDelete(context);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'add',
                      child: Text('Add set'),
                    ),
                    if (exercise.sets.length > 1)
                      const PopupMenuItem<String>(
                        value: 'remove',
                        child: Text('Remove last set'),
                      ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Delete exercise'),
                    ),
                  ],
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var index = 0; index < exercise.sets.length; index++)
                  FilterChip(
                    label: Text(_setLabel(exercise.sets[index])),
                    selected: exercise.sets[index].completed,
                    onSelected: (_) => store.toggleSet(exercise.id, index),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    if (store.history.isEmpty) {
      return const _EmptyState(
        icon: Icons.history,
        title: 'No finished workouts',
        message:
            'Finish a workout to keep a log of your completed sets and reps.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: store.history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final session = store.history[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            leading: CircleAvatar(
              child: const Icon(Icons.emoji_events_outlined),
            ),
            title: Text(formatDateTime(session.finishedAt)),
            subtitle: Text(
              '${session.exercises.length} exercises - '
              '${session.completedSets}/${session.totalSets} sets - '
              '${formatNumber(session.volume)} kg',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              for (final record in session.exercises)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(record.name),
                  subtitle: Text(
                    '${record.completedSets}/${record.totalSets} sets - '
                    '${record.repsLabel} reps',
                  ),
                  trailing: Text('${formatNumber(record.volume)} kg'),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
