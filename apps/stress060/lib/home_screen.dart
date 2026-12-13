import 'package:flutter/material.dart';

import 'exercise_detail_screen.dart';
import 'models.dart';
import 'new_exercise_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _addExercise() async {
    final input = await showNewExerciseSheet(context);
    if (input == null) return;
    _log.addExercise(input.name, input.targetSets, input.targetReps);
  }

  void _openExercise(Exercise exercise) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ExerciseDetailScreen(log: _log, exercise: exercise),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          if (_log.exercises.isEmpty) return const _EmptyState();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            itemCount: _log.exercises.length,
            itemBuilder: (context, index) {
              final exercise = _log.exercises[index];
              return _ExerciseCard(
                exercise: exercise,
                onOpen: () => _openExercise(exercise),
                onDelete: () => _log.removeExercise(exercise.id),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-exercise-fab'),
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
    );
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
          Icon(Icons.fitness_center,
              size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add exercise" to start logging sets and reps.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onOpen,
    required this.onDelete,
  });

  final Exercise exercise;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        exercise.targetSets == 0 ? 0.0 : exercise.sets.length / exercise.targetSets;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        title: Text(exercise.name, style: theme.textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${exercise.sets.length}/${exercise.targetSets} sets · '
              '${exercise.targetReps} reps each',
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exercise.complete)
              Icon(Icons.check_circle,
                  color: theme.colorScheme.primary, size: 22),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete exercise',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
