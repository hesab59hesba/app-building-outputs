import 'package:flutter/material.dart';

import '../data.dart';
import '../models.dart';
import 'timer_screen.dart';

class PlanDetailScreen extends StatelessWidget {
  final WorkoutPlan plan;

  const PlanDetailScreen({super.key, required this.plan});

  int _daySeconds(PlanDay day) {
    final rest = 15 * (day.items.length - 1);
    return day.items.fold(0, (sum, item) => sum + item.seconds) + rest;
  }

  void _startDay(BuildContext context, PlanDay day) {
    final items = <WorkoutItem>[
      for (final item in day.items)
        WorkoutItem(
          exercise: exerciseById[item.exerciseId]!,
          seconds: item.seconds,
        ),
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimerScreen(title: '${plan.title} — ${day.title}', items: items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(plan.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(plan.emoji,
                        style: const TextStyle(fontSize: 64)),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Chip(
                      avatar: const Icon(Icons.signal_cellular_alt, size: 18),
                      label: Text(plan.level),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(plan.description,
                      style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < plan.days.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: Text('${i + 1}'),
                ),
                title: Text(
                  plan.days[i].title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${plan.days[i].items.length} تمارين · '
                  '${_daySeconds(plan.days[i]) ~/ 60} د تقريبًا',
                ),
                childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                children: [
                  for (final item in plan.days[i].items)
                    ListTile(
                      dense: true,
                      leading: Text(exerciseById[item.exerciseId]!.emoji,
                          style: const TextStyle(fontSize: 22)),
                      title: Text(exerciseById[item.exerciseId]!.name),
                      trailing: Text('${item.seconds} ث'),
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('ابدأ هذا اليوم'),
                    onPressed: () => _startDay(context, plan.days[i]),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
