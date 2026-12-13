import 'package:flutter/material.dart';

import '../models.dart';
import '../tracker.dart';
import 'add_expense_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker = TrackerScope.of(context);
    final expenses = tracker.expenses;

    return Scaffold(
      appBar: AppBar(title: const Text('Mass')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddExpenseSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _TotalCard(tracker: tracker),
            ),
            if (tracker.totalSpent > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _CategoryBreakdown(tracker: tracker),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _FilterChips(tracker: tracker),
            ),
            const Divider(height: 1),
            Expanded(
              child: expenses.isEmpty
                  ? _EmptyState(hasFilter: tracker.filter != null)
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: expenses.length,
                      itemBuilder: (context, index) => _ExpenseTile(
                        tracker: tracker,
                        expense: expenses[index],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total spent', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              formatAmount(tracker.totalSpent),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${tracker.entryCount} ${tracker.entryCount == 1 ? 'expense' : 'expenses'}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final total = tracker.totalSpent;
    final categories =
        Category.values.where((c) => tracker.spentOn(c) > 0).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final category in categories)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(category.icon,
                            size: 16, color: category.color),
                        const SizedBox(width: 6),
                        Text(category.label,
                            style: theme.textTheme.bodyMedium),
                        const Spacer(),
                        Text(
                          formatAmount(tracker.spentOn(category)),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: total > 0 ? tracker.spentOn(category) / total : 0,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                      color: category.color,
                      backgroundColor: colorScheme.surfaceContainerHighest,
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

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: tracker.filter == null,
              onSelected: (_) => tracker.setFilter(null),
            ),
          ),
          for (final category in Category.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category.label),
                selected: tracker.filter == category,
                onSelected: (_) => tracker.setFilter(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.tracker, required this.expense});

  final ExpenseTracker tracker;
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        tracker.removeExpense(expense.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Deleted "${expense.title}"')),
          );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: colorScheme.errorContainer,
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: expense.category.color.withAlpha(36),
          foregroundColor: expense.category.color,
          child: Icon(expense.category.icon, size: 20),
        ),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle:
            Text('${expense.category.label} • ${formatDate(expense.date)}'),
        trailing: Text(
          formatAmount(expense.amount),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilter});

  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasFilter
                ? Icons.filter_alt_off_outlined
                : Icons.savings_outlined,
            size: 48,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            hasFilter ? 'No expenses in this category' : 'No expenses yet',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            hasFilter
                ? 'Try another filter or add a new expense.'
                : 'Tap "Add expense" to log your first one.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
