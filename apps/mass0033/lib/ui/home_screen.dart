import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_store.dart';
import '../util/format.dart';
import 'add_expense_sheet.dart';

/// Shows the monthly total, a per-category breakdown and the list of
/// expenses (swipe a row to delete it).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  Future<void> _openAddSheet(BuildContext context) async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const AddExpenseSheet(),
    );
    if (expense != null) {
      store.add(expense);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mass mass0033')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add expense',
        onPressed: () => _openAddSheet(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final expenses = store.expenses;
          if (expenses.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.savings_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 12),
                  const Text('No expenses yet'),
                  const Text('Tap + to record your first one'),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _SummaryCard(store: store),
              const SizedBox(height: 8),
              for (final expense in expenses)
                _ExpenseTile(
                  expense: expense,
                  onDelete: () {
                    store.remove(expense.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text('Removed "${expense.title}"')),
                      );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spent this month',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              formatMoney(store.totalThisMonth),
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in store.totalsByCategory.entries)
                  Chip(
                    avatar: Icon(
                      entry.key.icon,
                      size: 18,
                      color: entry.key.color,
                    ),
                    label: Text('${entry.key.label} ${formatMoney(entry.value)}'),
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
  const _ExpenseTile({required this.expense, required this.onDelete});

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: expense.category.color.withValues(alpha: 0.15),
          foregroundColor: expense.category.color,
          child: Icon(expense.category.icon),
        ),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${expense.category.label} · ${formatDate(expense.date)}'),
        trailing: Text(
          formatMoney(expense.amount),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}
