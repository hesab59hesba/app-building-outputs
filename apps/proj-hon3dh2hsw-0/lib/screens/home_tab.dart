import 'package:flutter/material.dart';

import '../models/drink_type.dart';
import '../models/water_entry.dart';
import '../state/hydration_state.dart';
import '../utils/formatters.dart';
import '../widgets/progress_ring.dart';

/// Home tab: progress ring, drink picker, and today's log.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.state});

  final HydrationState state;

  void _addDrink(BuildContext context, DrinkType type) {
    state.addDrink(type);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'تمت إضافة ${type.name} (+${type.hydrationMl(type.defaultAmountMl)} مل ترطيب)',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final entries = state.todayEntries;
    final streak = state.streak;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ProgressRing(
                  progress: state.todayProgress,
                  goalMl: state.goalMl,
                  currentMl: state.todayHydrationMl,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        streak > 0
                            ? '🔥 سلسلة $streak ${streak == 1 ? 'يوم' : 'أيام'}'
                            : 'ابدأ سلسلتك اليوم 🔥',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('الهدف اليومي: ${state.goalMl} مل',
                          style: textTheme.bodyLarge),
                      const SizedBox(height: 4),
                      Text(
                        'محسوب حسب وزنك (${state.weightKg.round()} كجم)',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text('شربت اليوم: ${state.todayHydrationMl} مل',
                          style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('ماذا شربت؟', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.1,
          children: [
            for (final type in state.drinkTypes)
              _DrinkCard(type: type, onAdd: () => _addDrink(context, type)),
          ],
        ),
        const SizedBox(height: 16),
        Text('سجل اليوم (${entries.length})', style: textTheme.titleLarge),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('لا مشروبات بعد — أضف أول كوب من الأعلى 💧')),
          ),
        for (final entry in entries.reversed)
          _EntryTile(
            entry: entry,
            drinkType: state.typeById(entry.drinkTypeId),
            onDelete: () => state.removeTodayEntry(entry),
          ),
      ],
    );
  }
}

class _DrinkCard extends StatelessWidget {
  const _DrinkCard({required this.type, required this.onAdd});

  final DrinkType type;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(type.icon, color: type.color, size: 28),
              const SizedBox(height: 6),
              Text(type.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '+${type.defaultAmountMl} مل',
                style: textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.drinkType,
    required this.onDelete,
  });

  final WaterEntry entry;
  final DrinkType drinkType;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: drinkType.color,
          foregroundColor: Colors.white,
          child: Icon(drinkType.icon, size: 20),
        ),
        title: Text('${drinkType.name} · ${entry.amountMl} مل'),
        subtitle: Text(
          '${clockLabel(entry.time)} · ترطيب ${entry.hydrationMl} مل',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'حذف',
          onPressed: onDelete,
        ),
      ),
    );
  }
}
