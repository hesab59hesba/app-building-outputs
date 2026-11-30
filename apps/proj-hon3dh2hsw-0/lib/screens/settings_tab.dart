import 'package:flutter/material.dart';

import '../state/hydration_state.dart';

/// Settings: weight-based smart goal and reminder preferences.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.state});

  final HydrationState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الوزن والهدف الذكي', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text('الهدف اليومي = 35 مل لكل كيلوجرام من وزن الجسم.'),
                const SizedBox(height: 8),
                Text(
                  '${state.weightKg.round()} كجم ← ${state.goalMl} مل يوميًا',
                  style: textTheme.titleMedium,
                ),
                Slider(
                  value: state.weightKg,
                  min: 40,
                  max: 150,
                  divisions: 110,
                  label: '${state.weightKg.round()} كجم',
                  onChanged: state.setWeight,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('تذكيرات شرب الماء'),
            subtitle: const Text('تنبيهات داخل التطبيق أثناء استخدامه.'),
            value: state.reminderEnabled,
            onChanged: state.setReminderEnabled,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('فاصل التذكير', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: [
                    for (final minutes in const [30, 60, 90, 120])
                      ButtonSegment<int>(
                        value: minutes,
                        label: Text('$minutes د'),
                      ),
                  ],
                  selected: {state.reminderIntervalMinutes},
                  onSelectionChanged: (selection) =>
                      state.setReminderInterval(selection.first),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('يعمل بالكامل دون إنترنت'),
            subtitle: Text(
              'البيانات محفوظة داخل الذاكرة لأغراض العرض — أعد تشغيل التطبيق لتبدأ يومًا جديدًا.',
            ),
          ),
        ),
      ],
    );
  }
}
