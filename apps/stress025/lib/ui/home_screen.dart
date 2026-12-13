import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_store.dart';
import 'add_workout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutStore _store = WorkoutStore();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress025')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add workout'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final workouts = _store.workouts;
          if (workouts.isEmpty) {
            return const _EmptyState();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _SummaryCard(store: _store),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: workouts.length,
                  itemBuilder: (context, index) {
                    final workout = workouts[index];
                    return _WorkoutCard(
                      workout: workout,
                      onCompleteSet: () => _store.completeSet(workout.id),
                      onUndoSet: () => _store.undoSet(workout.id),
                      onConfirmRemove: () => _confirmRemove(workout),
                      onRemoved: () => _store.removeWorkout(workout.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openAddSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddWorkoutSheet(store: _store),
    );
    if (!(added ?? false) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workout added to the log')),
    );
  }

  Future<bool> _confirmRemove(Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove workout?'),
        content: Text('Delete "${workout.name}" from the log?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _Stat(label: 'Workouts', value: '${store.workouts.length}'),
            _Stat(label: 'Sets', value: '${store.doneSets}/${store.totalSets}'),
            _Stat(label: 'Reps done', value: '${store.doneReps}'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({
    required this.workout,
    required this.onCompleteSet,
    required this.onUndoSet,
    required this.onConfirmRemove,
    required this.onRemoved,
  });

  final Workout workout;
  final VoidCallback onCompleteSet;
  final VoidCallback onUndoSet;
  final Future<bool> Function() onConfirmRemove;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final done = workout.isDone;
    return Dismissible(
      key: ValueKey<String>('workout-${workout.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmRemove(),
      onDismissed: (_) => onRemoved(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        color: colorScheme.errorContainer,
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      child: Card(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: done
                ? colorScheme.primaryContainer
                : colorScheme.secondaryContainer,
            foregroundColor: done
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSecondaryContainer,
            child: Icon(done ? Icons.check : Icons.fitness_center),
          ),
          title: Text(
            workout.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(_detailsLabel()),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: workout.sets == 0
                            ? 0
                            : workout.completedSets / workout.sets,
                        minHeight: 6,
                        color: done
                            ? colorScheme.primary
                            : colorScheme.secondary,
                        backgroundColor: colorScheme.secondaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${workout.completedSets}/${workout.sets} sets'),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: workout.completedSets == 0 ? null : onUndoSet,
                icon: const Icon(Icons.remove_circle_outline),
                tooltip: 'Undo last set',
              ),
              IconButton(
                onPressed: onCompleteSet,
                icon: Icon(done ? Icons.task_alt : Icons.add_circle_outline),
                tooltip: 'Complete a set',
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _detailsLabel() {
    final weight = workout.weightKg;
    final base = '${workout.sets} sets × ${workout.reps} reps';
    return weight == null ? base : '$base @ ${weight}kg';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fitness_center, size: 72, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No workouts yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add workout" to log your first exercise.',
            style:
                theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}
