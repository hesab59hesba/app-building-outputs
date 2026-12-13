import 'package:flutter/material.dart';

import 'workout_log.dart';

class ExercisePage extends StatelessWidget {
  const ExercisePage({super.key, required this.log, required this.exercise});

  final WorkoutLog log;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete exercise',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final sets = exercise.sets;
          if (sets.isEmpty) {
            return _EmptySetsMessage(name: exercise.name);
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: sets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              return _SetCard(
                log: log,
                exercise: exercise,
                entry: sets[index],
                index: index,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addSet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add set'),
      ),
    );
  }

  Future<void> _addSet(BuildContext context) async {
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    final result = await showDialog<(double, int)>(
      context: context,
      builder: (_) => _AddSetDialog(
        initialWeight: last?.weight ?? 20,
        initialReps: last?.reps ?? 8,
      ),
    );
    if (result != null) {
      log.addSet(exercise, result.$1, result.$2);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${exercise.name}?'),
        content: const Text(
          'This removes the exercise and all of its logged sets.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      log.removeExercise(exercise);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _SetCard extends StatelessWidget {
  const _SetCard({
    required this.log,
    required this.exercise,
    required this.entry,
    required this.index,
  });

  final WorkoutLog log;
  final Exercise exercise;
  final ExerciseSet entry;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Checkbox(
          value: entry.done,
          onChanged: (_) => log.toggleSet(exercise, entry),
        ),
        title: Text(
          'Set ${index + 1}',
          style: entry.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.outline,
                )
              : null,
        ),
        subtitle: Text('${formatWeight(entry.weight)} kg × ${entry.reps} reps'),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Delete set',
          onPressed: () => log.removeSet(exercise, entry),
        ),
        onTap: () => log.toggleSet(exercise, entry),
      ),
    );
  }
}

class _EmptySetsMessage extends StatelessWidget {
  const _EmptySetsMessage({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 16),
          Text('No sets for $name yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add set" to log your first one.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog({
    required this.initialWeight,
    required this.initialReps,
  });

  final double initialWeight;
  final int initialReps;

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController =
      TextEditingController(text: formatWeight(widget.initialWeight));
  late final TextEditingController _repsController =
      TextEditingController(text: '${widget.initialReps}');

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weightController,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (value) {
                final weight = _parseWeight(value);
                if (weight == null || weight < 0) {
                  return 'Enter a weight in kg';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                prefixIcon: Icon(Icons.repeat),
              ),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps < 1) {
                  return 'Enter a rep count';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final weight = _parseWeight(_weightController.text);
    final reps = int.tryParse(_repsController.text);
    if (weight == null || reps == null) {
      return;
    }
    Navigator.pop(context, (weight, reps));
  }
}

double? _parseWeight(String? raw) {
  if (raw == null) {
    return null;
  }
  return double.tryParse(raw.trim().replaceAll(',', '.'));
}
