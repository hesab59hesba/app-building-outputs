import 'package:flutter/material.dart';

import '../format.dart';
import '../models/expense.dart';
import '../state/expense_store.dart';
import 'record_tab.dart' show EmptyMonth;

class SummaryTab extends StatelessWidget {
  const SummaryTab({
    super.key,
    required this.store,
    required this.month,
    required this.onAdd,
  });

  final ExpenseStore store;
  final DateTime month;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expenses = store.expensesInMonth(month);

    if (expenses.isEmpty) {
      return EmptyMonth(
        title: 'لا توجد بيانات لهذا الشهر',
        message: 'أضف مصروفًا لتظهر المتوسطات والتصنيفات.',
        actionLabel: 'أضف مصروفًا',
        onAdd: onAdd,
      );
    }

    final now = DateTime.now();
    final daysElapsed =
        isSameMonth(month, now) ? now.day : daysInMonth(month);
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final dailyAverage = total / daysElapsed;
    final expenseAverage = total / expenses.length;

    var sixMonthTotal = 0.0;
    for (var i = 0; i < 6; i++) {
      sixMonthTotal +=
          store.totalInMonth(DateTime(month.year, month.month - i));
    }
    final sixMonthAverage = sixMonthTotal / 6;

    final byCategory = <ExpenseCategory, double>{};
    final countByCategory = <ExpenseCategory, int>{};
    for (final expense in expenses) {
      byCategory.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
      countByCategory.update(
        expense.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 140),
      children: [
        Text(
          'إجمالي الشهر',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            money(total),
            style: textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Divider(color: scheme.outlineVariant, height: 1),
        _StatRow(
          label: 'المتوسط اليومي',
          value: money(dailyAverage),
        ),
        Divider(color: scheme.outlineVariant, height: 1),
        _StatRow(
          label: 'متوسط المصروف',
          value: money(expenseAverage),
        ),
        Divider(color: scheme.outlineVariant, height: 1),
        _StatRow(
          label: 'متوسط ٦ أشهر',
          value: money(sixMonthAverage),
        ),
        Divider(color: scheme.outlineVariant, height: 1),
        _StatRow(
          label: 'عدد المصروفات',
          value: operationsLabel(expenses.length),
        ),
        Divider(color: scheme.outlineVariant, height: 1),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text('حسب التصنيف', style: textTheme.titleMedium),
            ),
            Text(
              '${categories.length} ${categories.length == 1 ? 'تصنيف' : 'تصنيفات'}',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < categories.length; i++) ...[
          _CategoryRow(
            category: categories[i].key,
            amount: categories[i].value,
            share: total > 0 ? categories[i].value / total : 0,
            count: countByCategory[categories[i].key] ?? 0,
          ),
          if (i != categories.length - 1)
            Divider(color: scheme.outlineVariant, height: 1),
        ],
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                style: textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.share,
    required this.count,
  });

  final ExpenseCategory category;
  final double amount;
  final double share;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final percent = share * 100;
    final percentLabel =
        percent > 0 && percent < 1 ? '<1%' : '${percent.round()}%';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              category.icon,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      money(amount),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: share),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    curve: Curves.easeOut,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value.clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: scheme.surfaceContainerHigh,
                      color: scheme.primary,
                      semanticsLabel: 'نسبة ${category.label}',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$percentLabel من الإجمالي • ${operationsLabel(count)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
