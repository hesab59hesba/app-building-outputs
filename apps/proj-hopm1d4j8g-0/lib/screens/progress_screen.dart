import 'package:flutter/material.dart';

import '../controller.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  static const List<String> _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appController,
      builder: (context, _) {
        final logs = appController.logs.reversed.toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _StatCard(
                  value: '${appController.totalWorkouts}',
                  label: 'تمارين',
                  icon: Icons.fitness_center,
                ),
                const SizedBox(width: 8),
                _StatCard(
                  value: '${appController.totalSeconds ~/ 60}',
                  label: 'دقائق',
                  icon: Icons.timer,
                ),
                const SizedBox(width: 8),
                _StatCard(
                  value: '${appController.totalKcal}',
                  label: 'سعرات',
                  icon: Icons.local_fire_department,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _WeeklyChart(
              days: List.generate(
                7,
                (i) => DateTime.now().subtract(Duration(days: 6 - i)),
              ),
            ),
            const SizedBox(height: 16),
            Text('سجل التمارين', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (logs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.fitness_center,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 12),
                      const Text(
                        'لا توجد تمارين مسجلة بعد',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text('ابدأ من تبويب الخطط وسجّل أول تمرين!'),
                    ],
                  ),
                ),
              )
            else
              for (final log in logs)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: const Icon(Icons.fitness_center, size: 20),
                    ),
                    title: Text(log.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${log.date.day}/${log.date.month}/${log.date.year}',
                    ),
                    trailing: Text(
                      '${log.seconds ~/ 60} د · ${log.kcal} ك',
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<DateTime> days;

  const _WeeklyChart({required this.days});

  @override
  Widget build(BuildContext context) {
    final values = days.map((d) => appController.secondsOnDay(d)).toList();
    final maxSeconds =
        values.fold<int>(1, (maxValue, v) => v > maxValue ? v : maxValue);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('آخر 7 أيام (دقائق لكل يوم)',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < days.length; i++)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (values[i] > 0)
                          Text('${values[i] ~/ 60}',
                              style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Container(
                          width: 28,
                          height:
                              (values[i] / maxSeconds * 100).clamp(6.0, 100.0),
                          decoration: BoxDecoration(
                            color: values[i] > 0
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 40,
                          child: Text(
                            ProgressScreen._weekdays[days[i].weekday - 1],
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
