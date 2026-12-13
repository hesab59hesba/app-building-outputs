import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'expenses_model.dart';
import 'models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.model});

  final ExpensesModel model;

  void _removeExpense(BuildContext context, Expense expense) {
    model.remove(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Removed "${expense.title}"')));
  }

  @override
  Widget build(BuildContext context) {
    final List<Expense> expenses = model.expenses;
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddExpenseSheet(context, model),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: expenses.isEmpty
          ? const _EmptyView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: <Widget>[
                _SummaryCard(total: model.total, byCategory: model.byCategory),
                const SizedBox(height: 12),
                for (final Expense expense in expenses)
                  _ExpenseTile(
                    key: ValueKey<String>(expense.id),
                    expense: expense,
                    onDelete: () => _removeExpense(context, expense),
                  ),
              ],
            ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.savings_outlined, size: 72, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No expenses yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add expense" to log your first one.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.byCategory});

  final double total;
  final Map<Category, double> byCategory;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Total spent', style: theme.textTheme.labelMedium),
            Text(formatMoney(total), style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (final MapEntry<Category, double> entry in byCategory.entries)
                  if (entry.value > 0)
                    Chip(
                      avatar: Icon(entry.key.icon, size: 18),
                      label: Text('${entry.key.label} · ${formatMoney(entry.value)}'),
                      visualDensity: VisualDensity.compact,
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    super.key,
    required this.expense,
    required this.onDelete,
  });

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Dismissible(
      key: ValueKey<String>(expense.id),
      direction: DismissDirection.endToStart,
      onDismissed: (DismissDirection direction) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CircleAvatar(child: Icon(expense.category.icon)),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle:
              Text('${expense.category.label} · ${formatDate(expense.date)}'),
          trailing: Text(
            formatMoney(expense.amount),
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
