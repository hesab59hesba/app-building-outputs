import 'package:flutter/material.dart';

import 'dialogs.dart';
import 'models.dart';
import 'store.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    super.key,
    required this.store,
    required this.workoutId,
  });

  final WorkoutStore store;
  final String workoutId;

  Future<void> _addExercise(BuildContext context) async {
    final name = await promptText(
      context,
      title: 'Add exercise',
      hint: 'e.g. Bench Press',
      confirmLabel: 'Add',
    );
    if (name == null) return;
    store.addExercise(workoutId, name);
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final last = exercise.sets.isNotEmpty ? exercise.sets.last : null;
    final input = await promptSet(
      context,
      title: 'Log set · ${exercise.name}',
      initialReps: last?.reps ?? 8,
      initialWeight: last?.weight == null ? '' : _formatWeight(last!.weight!),
    );
    if (input == null) return;
    store.addSet(workoutId, exercise.id, reps: input.reps, weight: input.weight);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final workout = store.byId(workoutId);
        if (workout == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This workout was deleted.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(workout.name),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Text(
                    '${workout.completedSets}/${workout.totalSets}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addExercise(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              _SummaryHeader(workout: workout),
              const SizedBox(height: 16),
              if (workout.exercises.isEmpty)
                const _EmptyExercises()
              else
                ...workout.exercises.map(
                  (exercise) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExerciseCard(
                      store: store,
                      workoutId: workout.id,
                      exercise: exercise,
                      onAddSet: () => _addSet(context, exercise),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

String _formatWeight(double weight) {
  return weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            _Stat(label: 'Sets', value: '${workout.totalSets}'),
            _Stat(label: 'Reps', value: '${workout.totalReps}'),
            _Stat(label: 'Volume', value: '${_formatWeight(workout.volume)} kg'),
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
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Text('🗒️', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add exercise" to log your first movement.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.store,
    required this.workoutId,
    required this.exercise,
    required this.onAddSet,
  });

  final WorkoutStore store;
  final String workoutId;
  final Exercise exercise;
  final VoidCallback onAddSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                Text(
                  '${exercise.sets.length} sets',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') {
                      store.removeExercise(workoutId, exercise.id);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'delete', child: Text('Remove exercise')),
                  ],
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
                child: Text(
                  'No sets logged yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...List.generate(exercise.sets.length, (index) {
                final set = exercise.sets[index];
                return _SetRow(
                  index: index,
                  set: set,
                  onToggle: () =>
                      store.toggleSet(workoutId, exercise.id, set.id),
                  onRemove: () =>
                      store.removeSet(workoutId, exercise.id, set.id),
                );
              }),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      decoration: set.completed ? TextDecoration.lineThrough : null,
      color: set.completed ? muted : null,
    );

    return Row(
      children: [
        Checkbox(
          value: set.completed,
          onChanged: (_) => onToggle(),
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 56,
          child: Text('Set ${index + 1}', style: textStyle),
        ),
        Expanded(
          child: Text(
            '${set.reps} reps',
            style: textStyle,
          ),
        ),
        Text(
          set.weight == null ? 'bodyweight' : '${_formatWeight(set.weight!)} kg',
          style: textStyle?.copyWith(color: muted),
        ),
        IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18),
          tooltip: 'Remove set',
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
