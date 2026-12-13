import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'models.dart';
import 'store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ExpenseStore _store = ExpenseStore();

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddExpenseSheet(onSave: _store.addExpense),
    );
  }

  void _deleteExpense(Expense expense) {
    _store.deleteExpense(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.addExpense(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add expense',
        onPressed: _openAddSheet,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final expenses = _store.expenses;
          if (expenses.isEmpty) {
            return const _EmptyState();
          }
          final total = _store.total;
          final totalsByCategory = _store.totalsByCategory;
          return ListView.builder(
            itemCount: expenses.length + 3,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _TotalCard(total: total, count: expenses.length);
              }
              if (index == 1) {
                return _CategoryBreakdown(
                  totals: totalsByCategory,
                  total: total,
                );
              }
              if (index == 2) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text('Expenses', style: theme.textTheme.titleMedium),
                );
              }
              final expense = expenses[index - 3];
              return Dismissible(
                key: ValueKey(expense.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: theme.colorScheme.errorContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                onDismissed: (_) => _deleteExpense(expense),
                child: _ExpenseTile(expense: expense),
              );
            },
          );
        },
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total spent',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    money(total),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count expenses tracked',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.savings_rounded, size: 40, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.totals, required this.total});

  final Map<ExpenseCategory, double> totals;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final entry in totals.entries) ...[
              Row(
                children: [
                  Icon(entry.key.icon, size: 16, color: entry.key.color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      entry.key.label,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(money(entry.value), style: theme.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: entry.value / total,
                minHeight: 6,
                color: entry.key.color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              if (entry.key != totals.keys.last) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: expense.category.color.withValues(alpha: 0.16),
        foregroundColor: expense.category.color,
        child: Icon(expense.category.icon, size: 20),
      ),
      title: Text(
        expense.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text('${expense.category.label} · ${shortDate(expense.date)}'),
      trailing: Text(
        money(expense.amount),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.savings_outlined, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No expenses yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap + to add your first expense',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
