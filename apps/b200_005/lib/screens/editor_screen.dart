import 'package:flutter/material.dart';

import '../models.dart';
import '../workout_log.dart';

class WorkoutEditorScreen extends StatefulWidget {
  const WorkoutEditorScreen({super.key, required this.log});

  final WorkoutLog log;

  @override
  State<WorkoutEditorScreen> createState() => _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends State<WorkoutEditorScreen> {
  late final TextEditingController _nameController;
  final List<Exercise> _exercises = <Exercise>[];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: 'Workout ${widget.log.workouts.length + 1}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New workout'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Workout name',
              prefixIcon: Icon(Icons.edit_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          if (_exercises.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.format_list_numbered,
                    color: theme.colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No exercises yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add an exercise to start logging sets and reps.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ..._exercises.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExerciseEditorCard(
                      exercise: entry.value,
                      onChanged: () => setState(() {}),
                      onRemove: () => setState(
                        () => _exercises.removeAt(entry.key),
                      ),
                      onAddSet: () => setState(() {
                        final sets = entry.value.sets;
                        final last = sets.isEmpty ? null : sets.last;
                        sets.add(
                          WorkoutSet(
                            reps: last?.reps ?? 10,
                            weight: last?.weight ?? 0,
                          ),
                        );
                      }),
                      onRemoveSet: (setIndex) => setState(
                        () => entry.value.sets.removeAt(setIndex),
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }

  Future<void> _addExercise() async {
    final nameController = TextEditingController();
    var setCount = 3;
    var reps = 10;
    Exercise? created;
    try {
      created = await showDialog<Exercise>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Add exercise'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Exercise name',
                          hintText: 'e.g. Squat',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _DialogCounter(
                        label: 'Sets',
                        value: '$setCount',
                        onMinus: () => setDialogState(() {
                          if (setCount > 1) setCount--;
                        }),
                        onPlus: () => setDialogState(() {
                          if (setCount < 12) setCount++;
                        }),
                      ),
                      const SizedBox(height: 12),
                      _DialogCounter(
                        label: 'Reps per set',
                        value: '$reps',
                        onMinus: () => setDialogState(() {
                          if (reps > 1) reps--;
                        }),
                        onPlus: () => setDialogState(() {
                          if (reps < 100) reps++;
                        }),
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
                    onPressed: () {
                      final name = nameController.text.trim();
                      Navigator.pop(
                        context,
                        Exercise(
                          id: Ids.next('exercise'),
                          name: name.isEmpty ? 'Exercise' : name,
                          sets: List.generate(
                            setCount,
                            (_) => WorkoutSet(reps: reps),
                          ),
                        ),
                      );
                    },
                    child: const Text('Add'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
    }

    if (created != null && mounted) {
      setState(() => _exercises.add(created!));
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (_exercises.isEmpty) {
      _showMessage('Add at least one exercise before saving.');
      return;
    }
    final hasEmptySets = _exercises.any((exercise) => exercise.sets.isEmpty);
    if (hasEmptySets) {
      _showMessage('Every exercise needs at least one set.');
      return;
    }
    widget.log.addWorkout(
      Workout(
        id: Ids.next('workout'),
        name: name.isEmpty ? 'Workout' : name,
        date: DateTime.now(),
        exercises: _exercises,
      ),
    );
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ExerciseEditorCard extends StatelessWidget {
  const _ExerciseEditorCard({
    required this.exercise,
    required this.onChanged,
    required this.onRemove,
    required this.onAddSet,
    required this.onRemoveSet,
  });

  final Exercise exercise;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final VoidCallback onAddSet;
  final ValueChanged<int> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              '${exercise.sets.length} sets · ${exercise.totalReps} reps',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ...exercise.sets.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8, right: 8),
                    child: _SetEditorRow(
                      index: entry.key,
                      set: entry.value,
                      onChanged: onChanged,
                      onRemove: () => onRemoveSet(entry.key),
                    ),
                  ),
                ),
            TextButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetEditorRow extends StatelessWidget {
  const _SetEditorRow({
    required this.index,
    required this.set,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Set ${index + 1}', style: theme.textTheme.labelLarge),
            const Spacer(),
            IconButton(
              tooltip: 'Remove set',
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, size: 20),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _CounterCard(
                label: 'Reps',
                value: '${set.reps}',
                onMinus: () {
                  if (set.reps > 1) {
                    set.reps--;
                    onChanged();
                  }
                },
                onPlus: () {
                  set.reps++;
                  onChanged();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CounterCard(
                label: 'Weight (kg)',
                value: formatWeight(set.weight),
                onMinus: () {
                  if (set.weight >= 2.5) {
                    set.weight -= 2.5;
                    onChanged();
                  }
                },
                onPlus: () {
                  set.weight += 2.5;
                  onChanged();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: onMinus,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: onPlus,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}

class _DialogCounter extends StatelessWidget {
  const _DialogCounter({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
