import 'package:flutter/material.dart';

import 'models.dart';

/// Bottom-sheet form for creating a new exercise.
/// Pops with a [NewExerciseInput], or with null when dismissed.
Future<NewExerciseInput?> showNewExerciseSheet(BuildContext context) {
  return showModalBottomSheet<NewExerciseInput>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _NewExerciseSheet(),
  );
}

class _NewExerciseSheet extends StatefulWidget {
  const _NewExerciseSheet();

  @override
  State<_NewExerciseSheet> createState() => _NewExerciseSheetState();
}

class _NewExerciseSheetState extends State<_NewExerciseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _targetSets = 3;
  int _targetReps = 8;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(NewExerciseInput(
      name: _nameController.text.trim(),
      targetSets: _targetSets,
      targetReps: _targetReps,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New exercise', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('exercise-name-field'),
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                hintText: 'e.g. Bench press',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a name' : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Stepper(
                    label: 'Sets',
                    value: _targetSets,
                    onChanged: (v) => setState(() => _targetSets = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stepper(
                    label: 'Reps',
                    value: _targetReps,
                    onChanged: (v) => setState(() => _targetReps = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('save-exercise-button'),
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: value > 1 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
              tooltip: 'Decrease $label',
            ),
            Column(
              children: [
                Text(value.toString(), style: Theme.of(context).textTheme.titleMedium),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            IconButton(
              onPressed: value < 99 ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
              tooltip: 'Increase $label',
            ),
          ],
        ),
      ),
    );
  }
}
