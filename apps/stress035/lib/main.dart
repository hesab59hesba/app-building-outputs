import 'package:flutter/material.dart';

import 'workout_log.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress035',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const LogPage(),
    );
  }
}

class LogPage extends StatefulWidget {
  const LogPage({super.key});

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  final WorkoutLog _log = WorkoutLog();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress035')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExerciseDialog,
        icon: const Icon(Icons.add),
        label: const Text('Exercise'),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (context, _) {
          final exercises = _log.exercises;
          if (exercises.isEmpty) {
            return const Center(
              child: Text(
                'No exercises yet.\nTap "Exercise" to log your first set.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _StatChip(value: '${exercises.length}', label: 'exercises'),
                    _StatChip(value: '${_log.totalSets}', label: 'sets'),
                    _StatChip(value: '${_log.totalReps}', label: 'reps'),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return _ExerciseCard(exercise: exercise, log: _log);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addExerciseDialog() async {
    final nameCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New exercise'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Bench Press',
          ),
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      _log.addExercise(nameCtrl.text);
    }
    nameCtrl.dispose();
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final WorkoutLog log;

  const _ExerciseCard({required this.exercise, required this.log});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.fitness_center),
            title: Text(
              exercise.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete exercise',
              onPressed: () => log.removeExercise(exercise.id),
            ),
          ),
          if (exercise.sets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'No sets logged yet.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          for (var i = 0; i < exercise.sets.length; i++)
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 12,
                child: Text('${i + 1}'),
              ),
              title: Text(_setDescription(exercise.sets[i])),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Remove set',
                onPressed: () => log.removeSet(exercise.id, exercise.sets[i].id),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: TextButton.icon(
              onPressed: () => _addSetDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }

  String _setDescription(WorkoutSet set) {
    if (set.weight <= 0) return '${set.reps} reps (bodyweight)';
    return '${set.reps} reps × ${_formatWeight(set.weight)} kg';
  }

  String _formatWeight(double weight) {
    if (weight == weight.roundToDouble()) return weight.toInt().toString();
    return weight.toStringAsFixed(1);
  }

  Future<void> _addSetDialog(BuildContext context) async {
    final repsCtrl = TextEditingController();
    final weightCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Add set — ${exercise.name}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: repsCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reps'),
                validator: (value) {
                  final reps = int.tryParse(value ?? '');
                  if (reps == null || reps <= 0) {
                    return 'Enter a positive number';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight in kg (optional)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final weight = double.tryParse(value.trim());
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
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      log.addSet(
        exercise.id,
        reps: int.parse(repsCtrl.text.trim()),
        weight: double.tryParse(weightCtrl.text.trim()) ?? 0,
      );
    }
    repsCtrl.dispose();
    weightCtrl.dispose();
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;

  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: scheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}
