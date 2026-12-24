import 'package:flutter/material.dart';

import '../format.dart';
import '../models/expense.dart';
import '../state/expense_store.dart';

class RecordTab extends StatelessWidget {
  const RecordTab({
    super.key,
    required this.store,
    required this.month,
    required this.onAdd,
  });

  final ExpenseStore store;
  final DateTime month;
  final VoidCallback onAdd;

  void _delete(BuildContext context, Expense expense) {
    final messenger = ScaffoldMessenger.of(context);
    store.removeExpense(expense);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('تم حذف المصروف'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => store.restoreExpense(expense),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expenses = store.expensesInMonth(month);

    if (expenses.isEmpty) {
      return EmptyMonth(
        title: 'لا توجد مصروفات هذا الشهر',
        message: 'أضف أول مصروف ليظهر هنا، محفوظًا على جهازك دون إنترنت.',
        actionLabel: 'إضافة أول مصروف',
        onAdd: onAdd,
      );
    }

    final now = DateTime.now();
    final isCurrentMonth = isSameMonth(month, now);
    final today = dateOnly(now);
    final daysElapsed = isCurrentMonth ? now.day : daysInMonth(month);
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final dailyAverage = total / daysElapsed;
    final todayTotal = expenses
        .where((e) => e.date == today)
        .fold<double>(0, (sum, e) => sum + e.amount);
    final activeDays = expenses.map((e) => e.date).toSet().length;

    final groups = <DateTime, List<Expense>>{};
    for (final expense in expenses) {
      groups.putIfAbsent(dateOnly(expense.date), () => []).add(expense);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));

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
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MiniStat(
                label: isCurrentMonth ? 'اليوم' : 'أيام فيها صرف',
                value: isCurrentMonth ? money(todayTotal) : '$activeDays يوم',
              ),
            ),
            Container(
              width: 1,
              height: 42,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: scheme.outlineVariant,
            ),
            Expanded(
              child: _MiniStat(
                label: 'المتوسط اليومي',
                value: money(dailyAverage),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Divider(color: scheme.outlineVariant, height: 1),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text('المصروفات', style: textTheme.titleMedium),
            ),
            Text(
              operationsLabel(expenses.length),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    dayHeading(day),
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  money(
                    groups[day]!.fold<double>(0, (sum, e) => sum + e.amount),
                  ),
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          for (final expense in groups[day]!) ...[
            Dismissible(
              key: ValueKey(expense.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: scheme.onErrorContainer,
                ),
              ),
              onDismissed: (_) => _delete(context, expense),
              child: _ExpenseTile(expense: expense),
            ),
            Divider(
              height: 1,
              indent: 52,
              color: scheme.outlineVariant,
            ),
          ],
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(value, style: textTheme.titleMedium),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final note = expense.note.trim();
    final hasNote = note.isNotEmpty;
    final title = hasNote ? note : expense.category.label;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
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
              expense.category.icon,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
                if (hasNote) ...[
                  const SizedBox(height: 2),
                  Text(
                    expense.category.label,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            money(expense.amount),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class EmptyMonth extends StatelessWidget {
  const EmptyMonth({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAdd,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
