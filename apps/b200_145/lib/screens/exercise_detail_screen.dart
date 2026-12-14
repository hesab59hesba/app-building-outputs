import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../state/workout_log.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.log,
    required this.exercise,
  });

  final WorkoutLog log;
  final Exercise exercise;

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete exercise?'),
        content: Text('Remove "${exercise.name}" from your log?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      log.removeExercise(exercise);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final String weightLabel = exercise.weight == null
            ? ''
            : ' @ ${formatWeight(exercise.weight!)} kg';
        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name),
            actions: <Widget>[
              IconButton(
                tooltip: 'Delete exercise',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${exercise.sets} sets × ${exercise.reps} reps'
                        '$weightLabel',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: exercise.progress,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${exercise.completedSetsCount} of ${exercise.sets} '
                        'sets completed',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('Sets', style: theme.textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: () => exercise.isDone
                        ? log.reset(exercise)
                        : log.markAll(exercise),
                    icon: Icon(
                      exercise.isDone ? Icons.refresh : Icons.done_all,
                    ),
                    label: Text(exercise.isDone ? 'Reset' : 'Complete all'),
                  ),
                ],
              ),
              ...List<Widget>.generate(
                exercise.sets,
                (int index) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: exercise.isCompleted(index),
                    onChanged: (bool? value) => log.toggleSet(exercise, index),
                    title: Text('Set ${index + 1}'),
                    subtitle: Text('${exercise.reps} reps$weightLabel'),
                    secondary: CircleAvatar(child: Text('${index + 1}')),
                  ),
                ),
              ),
              if (exercise.isDone)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(Icons.emoji_events, color: Colors.amber.shade600),
                      const SizedBox(width: 8),
                      Text(
                        'All sets complete!',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
