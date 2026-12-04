import 'package:flutter/material.dart';

import '../data.dart';
import 'plan_detail_screen.dart';

class PlansTab extends StatelessWidget {
  const PlansTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('خطط جاهزة', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'خطط مجرّبة مقسومة على أيام، اختر خطتك وابدأ مباشرة.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        for (final plan in plans)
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
                child:
                    Text(plan.emoji, style: const TextStyle(fontSize: 30)),
              ),
              title: Text(
                plan.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${plan.level} · ${plan.days.length} أيام'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlanDetailScreen(plan: plan),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
