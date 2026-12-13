import 'package:flutter/widgets.dart';

import 'models.dart';

class ExpenseTracker extends ChangeNotifier {
  ExpenseTracker() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 54.20,
        category: Category.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25,
        category: Category.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie night',
        amount: 18.50,
        category: Category.other,
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];
  Category? _filter;

  List<Expense> get expenses {
    final result = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    return List.unmodifiable(result);
  }

  Category? get filter => _filter;

  int get entryCount => _expenses.length;

  double get totalSpent =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double spentOn(Category category) => _expenses
      .where((e) => e.category == category)
      .fold(0.0, (sum, e) => sum + e.amount);

  void addExpense({
    required String title,
    required double amount,
    required Category category,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setFilter(Category? category) {
    _filter = category;
    notifyListeners();
  }
}

class TrackerScope extends InheritedNotifier<ExpenseTracker> {
  const TrackerScope({
    super.key,
    required ExpenseTracker tracker,
    required super.child,
  }) : super(notifier: tracker);

  static ExpenseTracker of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TrackerScope>()!
        .notifier!;
  }
}
