import 'package:flutter/material.dart';

import '../models.dart';
import '../workout_log.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({
    super.key,
    required this.log,
    required this.workoutId,
  });

  final WorkoutLog log;
  final String workoutId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final workout = log.workoutById(workoutId);
        if (workout == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Workout')),
            body: const Center(child: Text('This workout has been deleted.')),
          );
        }
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(workout.name),
            actions: [
              IconButton(
                tooltip: 'Delete workout',
                onPressed: () => _confirmDelete(context, workout),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Text(
                formatDateTime(workout.date),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(
                    icon: Icons.fitness_center,
                    label: '${workout.exercises.length} exercises',
                  ),
                  _Chip(
                    icon: Icons.repeat,
                    label: '${workout.totalSets} sets',
                  ),
                  _Chip(
                    icon: Icons.format_list_numbered,
                    label: '${workout.totalReps} reps',
                  ),
                  _Chip(
                    icon: Icons.check_circle_outline,
                    label: '${workout.completedSets} done',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...workout.exercises.map(
                (exercise) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ExerciseCard(
                    log: log,
                    workout: workout,
                    exercise: exercise,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap a set to mark it complete as you train.',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${workout.name}"?'),
        content: const Text('This workout will be removed from your log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      log.removeWorkout(workout.id);
      Navigator.of(context).pop();
    }
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.log,
    required this.workout,
    required this.exercise,
  });

  final WorkoutLog log;
  final Workout workout;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allDone =
        exercise.sets.isNotEmpty && exercise.completedSets == exercise.sets.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    allDone ? Icons.check : Icons.fitness_center,
                    size: 18,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${exercise.sets.length} sets · '
                        '${exercise.totalReps} reps',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${exercise.completedSets}/${exercise.sets.length}',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...exercise.sets.asMap().entries.map(
                  (entry) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: entry.value.completed,
                    onChanged: (_) => log.toggleSet(
                      workout.id,
                      exercise.id,
                      entry.key,
                    ),
                    title: Text('Set ${entry.key + 1}'),
                    subtitle: Text(
                      entry.value.weight > 0
                          ? '${entry.value.reps} reps · '
                              '${formatWeight(entry.value.weight)} kg'
                          : '${entry.value.reps} reps',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
