import 'package:flutter/material.dart';

import '../models.dart';
import 'timer_screen.dart';

class CategoryScreen extends StatelessWidget {
  final ExerciseCategory category;

  const CategoryScreen({super.key, required this.category});

  void _openDetails(BuildContext context, Exercise exercise) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(exercise.emoji, style: const TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  exercise.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.accessibility_new, size: 18),
                    label: Text(exercise.target),
                  ),
                  Chip(
                    avatar: const Icon(Icons.timer, size: 18),
                    label: Text('${exercise.defaultSeconds} ثانية للمجموعة'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_fire_department, size: 18),
                    label: Text('~${exercise.kcalPerMinute} ك/دقيقة'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(exercise.description,
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.fitness_center),
                label: const Text('ابدأ التمرين (3 مجموعات)'),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TimerScreen(
                        title: exercise.name,
                        items: List<WorkoutItem>.generate(
                          3,
                          (_) => WorkoutItem(
                            exercise: exercise,
                            seconds: exercise.defaultSeconds,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final exercise in category.exercises)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(exercise.emoji,
                      style: const TextStyle(fontSize: 30)),
                ),
                title: Text(
                  exercise.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${exercise.target} · ${exercise.defaultSeconds} ث · '
                  '~${exercise.kcalPerMinute} ك/د',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _openDetails(context, exercise),
              ),
            ),
        ],
      ),
    );
  }
}
