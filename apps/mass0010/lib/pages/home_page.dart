import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/workout_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WorkoutLog _log = WorkoutLog();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center),
            SizedBox(width: 8),
            Text('Mass'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-exercise-fab'),
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          if (_log.exercises.isEmpty) return const _EmptyState();
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [
              _SummaryCard(log: _log),
              for (final exercise in _log.exercises)
                _ExerciseCard(log: _log, exercise: exercise),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addExercise() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name != null) _log.addExercise(name);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 72, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap the Exercise button to log your first set.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final volume = log.totalVolume <= 0
        ? '—'
        : '${formatWeight(log.totalVolume)} kg';
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            _stat(theme, '${log.exercises.length}', 'exercises'),
            _stat(theme, '${log.totalSets}', 'sets'),
            _stat(theme, '${log.totalReps}', 'reps'),
            _stat(theme, volume, 'volume'),
          ],
        ),
      ),
    );
  }

  Widget _stat(ThemeData theme, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.log, required this.exercise});

  final WorkoutLog log;
  final LoggedExercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(Icons.fitness_center, color: theme.colorScheme.primary),
            title: Text(
              exercise.name,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(_setCountLabel),
            trailing: IconButton(
              tooltip: 'Delete exercise',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => log.removeExercise(exercise),
            ),
          ),
          for (var i = 0; i < exercise.sets.length; i++)
            _SetTile(
              index: i,
              set: exercise.sets[i],
              onDelete: () => log.removeSet(exercise, exercise.sets[i]),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _addSet(context),
                icon: const Icon(Icons.add),
                label: const Text('Add set'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _setCountLabel {
    final count = exercise.sets.length;
    return count == 1 ? '1 set' : '$count sets';
  }

  Future<void> _addSet(BuildContext context) async {
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    final result = await showDialog<WorkoutSet>(
      context: context,
      builder: (_) => _SetDialog(
        initialReps: last?.reps ?? 10,
        initialWeight: last?.weightKg ?? 0,
      ),
    );
    if (result != null) {
      log.addSet(exercise, reps: result.reps, weightKg: result.weightKg);
    }
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.index,
    required this.set,
    required this.onDelete,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 12,
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          '${index + 1}',
          style: theme.textTheme.labelSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      title: Text('${set.reps} reps × ${set.weightLabel}'),
      subtitle: set.weightKg > 0 ? Text('${set.volumeLabel} volume') : null,
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 20),
        tooltip: 'Delete set',
        onPressed: onDelete,
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'Bench press',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class _SetDialog extends StatefulWidget {
  const _SetDialog({required this.initialReps, required this.initialWeight});

  final int initialReps;
  final double initialWeight;

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reps;
  late final TextEditingController _weight;

  @override
  void initState() {
    super.initState();
    _reps = TextEditingController(text: '${widget.initialReps}');
    _weight = TextEditingController(
      text: widget.initialWeight <= 0
          ? ''
          : formatWeight(widget.initialWeight),
    );
  }

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final reps = int.parse(_reps.text.trim());
    final weightText = _weight.text.trim();
    final weight = weightText.isEmpty
        ? 0.0
        : double.parse(weightText.replaceAll(',', '.'));
    Navigator.of(context).pop(WorkoutSet(reps: reps, weightKg: weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log a set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _reps,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Reps',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final reps = int.tryParse(value ?? '');
                if (reps == null || reps <= 0) return 'Enter a number of reps';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weight,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                helperText: 'Leave empty for bodyweight',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                final weight = double.tryParse(text.replaceAll(',', '.'));
                if (weight == null || weight < 0) return 'Enter a valid weight';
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
        FilledButton(onPressed: _submit, child: const Text('Log set')),
      ],
    );
  }
}
