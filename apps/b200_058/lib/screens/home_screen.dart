import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_store.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/expense_tile.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseStore _store = ExpenseStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddExpense() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AddExpenseSheet(onSave: _store.addExpense),
    );
  }

  void _deleteExpense(Expense expense) {
    _store.removeExpense(expense);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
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
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final visible = _store.visibleExpenses;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expenses'),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SummaryCard(
                    total: _store.visibleTotal,
                    count: _store.visibleCount,
                    filter: _store.filter,
                  ),
                ),
                CategoryFilterBar(
                  selected: _store.filter,
                  onSelected: _store.setFilter,
                  countFor: _store.countFor,
                  totalCount: _store.expenses.length,
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: visible.isEmpty
                      ? _EmptyState(
                          filter: _store.filter,
                          onAdd: _openAddExpense,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final expense = visible[index];
                            return ExpenseTile(
                              expense: expense,
                              onDelete: () => _deleteExpense(expense),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddExpense,
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter, required this.onAdd});

  final ExpenseCategory? filter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.receipt_long_outlined, size: 64, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              filter == null
                  ? 'No expenses yet'
                  : 'No ${filter!.label.toLowerCase()} expenses',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Track what you spend by adding your first expense.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
            ),
          ],
        ),
      ),
    );
  }
}
