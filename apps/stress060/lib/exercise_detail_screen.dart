import 'package:flutter/material.dart';

import 'models.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.log,
    required this.exercise,
  });

  final WorkoutLog log;
  final Exercise exercise;

  Future<void> _logSet(BuildContext context) async {
    final input = await showDialog<LoggedSetInput>(
      context: context,
      builder: (_) => _LogSetDialog(defaultReps: exercise.targetReps),
    );
    if (input == null) return;
    log.logSet(exercise.id, input.reps, input.weightKg);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final current = log.byId(exercise.id) ?? exercise;
        return Scaffold(
          appBar: AppBar(title: Text(current.name)),
          body: _Body(
            exercise: current,
            onLogSet: () => _logSet(context),
            onRemoveSet: (index) => log.removeSet(current.id, index),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _logSet(context),
            icon: const Icon(Icons.done_all),
            label: const Text('Log set'),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.exercise,
    required this.onLogSet,
    required this.onRemoveSet,
  });

  final Exercise exercise;
  final VoidCallback onLogSet;
  final ValueChanged<int> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Target: ${exercise.targetSets} sets × '
                        '${exercise.targetReps} reps',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (exercise.complete)
                      Chip(
                        avatar: Icon(Icons.check,
                            size: 18, color: theme.colorScheme.onPrimary),
                        label: const Text('Complete'),
                        backgroundColor: theme.colorScheme.primary,
                        labelStyle:
                            TextStyle(color: theme.colorScheme.onPrimary),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Logged ${exercise.sets.length} of ${exercise.targetSets} sets.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Logged sets', style: theme.textTheme.titleSmall),
        if (exercise.sets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No sets logged yet — tap "Log set" after each attempt.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          )
        else
          ...List.generate(exercise.sets.length, (index) {
            final set = exercise.sets[index];
            final detail = set.weightLabel.isEmpty
                ? '${set.reps} reps'
                : '${set.reps} reps @ ${set.weightLabel}';
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(detail),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Remove set',
                  onPressed: () => onRemoveSet(index),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _LogSetDialog extends StatefulWidget {
  const _LogSetDialog({required this.defaultReps});

  final int defaultReps;

  @override
  State<_LogSetDialog> createState() => _LogSetDialogState();
}

class _LogSetDialogState extends State<_LogSetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _repsController =
      TextEditingController(text: widget.defaultReps.toString());
  final _weightController = TextEditingController();

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final weightText = _weightController.text.trim();
    final weight = weightText.isEmpty ? null : double.parse(weightText);
    Navigator.of(context).pop(LoggedSetInput(
      reps: int.parse(_repsController.text.trim()),
      weightKg: weight,
    ));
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
              key: const Key('set-reps-field'),
              controller: _repsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final reps = int.tryParse(value?.trim() ?? '');
                if (reps == null || reps < 1) return 'Enter reps (1 or more)';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('set-weight-field'),
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg, optional)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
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
        FilledButton(
          key: const Key('save-set-button'),
          onPressed: _submit,
          child: const Text('Save set'),
        ),
      ],
    );
  }
}
