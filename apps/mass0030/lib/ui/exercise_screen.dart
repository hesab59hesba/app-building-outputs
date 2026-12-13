import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({
    super.key,
    required this.store,
    required this.exerciseId,
  });

  final WorkoutStore store;
  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final exercise = store.find(exerciseId);
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Exercise not found')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(exercise.name)),
          body: exercise.sets.isEmpty
              ? _EmptySets(onAdd: () => _addSet(context, exercise))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        '${exercise.completedSets} / ${exercise.sets.length} '
                        'sets completed · ${exercise.totalReps} total reps',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    for (var i = 0; i < exercise.sets.length; i++)
                      _SetTile(
                        store: store,
                        exercise: exercise,
                        set: exercise.sets[i],
                        index: i,
                        onEdit: () => _editSet(context, exercise, exercise.sets[i]),
                      ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add-set',
            onPressed: () => _addSet(context, exercise),
            icon: const Icon(Icons.add),
            label: const Text('Add set'),
          ),
        );
      },
    );
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final result = await showDialog<(int, double)>(
      context: context,
      builder: (dialogContext) => const _SetDialog(title: 'Add set'),
    );
    if (result != null) {
      store.addSet(exercise.id, result.$1, result.$2);
    }
  }

  Future<void> _editSet(
    BuildContext context,
    Exercise exercise,
    SetEntry set,
  ) async {
    final result = await showDialog<(int, double)>(
      context: context,
      builder: (dialogContext) => _SetDialog(
        title: 'Edit set',
        initialReps: set.reps,
        initialWeight: set.weight,
      ),
    );
    if (result != null) {
      store.updateSet(exercise.id, set.id, result.$1, result.$2);
    }
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.store,
    required this.exercise,
    required this.set,
    required this.index,
    required this.onEdit,
  });

  final WorkoutStore store;
  final Exercise exercise;
  final SetEntry set;
  final int index;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final weightLabel = set.weight > 0
        ? '${formatWeight(set.weight)} kg'
        : 'bodyweight';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: set.done,
          onChanged: (_) => store.toggleSet(exercise.id, set.id),
        ),
        title: Text(
          'Set ${index + 1}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: set.done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('${set.reps} reps · $weightLabel'),
        trailing: IconButton(
          tooltip: 'Remove set',
          icon: const Icon(Icons.close),
          onPressed: () => store.removeSet(exercise.id, set.id),
        ),
        onTap: onEdit,
      ),
    );
  }
}

class _EmptySets extends StatelessWidget {
  const _EmptySets({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.replay_circle_filled_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No sets yet — log your first one'),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: onAdd, child: const Text('Add set')),
        ],
      ),
    );
  }
}

class _SetDialog extends StatefulWidget {
  const _SetDialog({
    required this.title,
    this.initialReps,
    this.initialWeight,
  });

  final String title;
  final int? initialReps;
  final double? initialWeight;

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _repsController = TextEditingController(
    text: widget.initialReps == null ? '' : '${widget.initialReps}',
  );
  late final TextEditingController _weightController = TextEditingController(
    text: widget.initialWeight == null || widget.initialWeight == 0
        ? ''
        : formatWeight(widget.initialWeight!),
  );

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final reps = int.parse(_repsController.text.trim());
    final weightText = _weightController.text.trim();
    final weight = weightText.isEmpty ? 0.0 : double.parse(weightText);
    Navigator.of(context).pop((reps, weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _repsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps < 1) {
                  return 'Enter a number of reps (1+)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight in kg (optional)',
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) {
                  return null;
                }
                final weight = double.tryParse(text);
                if (weight == null || weight < 0) {
                  return 'Enter a valid weight';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
