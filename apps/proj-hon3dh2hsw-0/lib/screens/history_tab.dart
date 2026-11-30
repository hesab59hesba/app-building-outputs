import 'package:flutter/material.dart';

import '../state/hydration_state.dart';
import '../utils/formatters.dart';
import '../widgets/weekly_chart.dart';

/// Weekly chart plus a two-week log.
class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key, required this.state});

  final HydrationState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final days = state.recentDays(14);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('الرسم الأسبوعي', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: WeeklyChart(days: state.last7Days),
          ),
        ),
        const SizedBox(height: 16),
        Text('آخر أسبوعين', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final day in days)
          Card(
            child: ListTile(
              title: Text(fullDateLabel(day.date)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${day.totalMl} مل من ${state.goalMl} مل'),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: day.progress.clamp(0.0, 1.0),
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                  ),
                ],
              ),
              trailing: Text('${(day.progress * 100).round()}%'),
            ),
          ),
      ],
    );
  }
}
