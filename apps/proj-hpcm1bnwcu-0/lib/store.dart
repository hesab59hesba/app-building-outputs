import 'package:flutter/foundation.dart';

import 'format.dart';
import 'models.dart';

class DayTotal {
  const DayTotal(this.day, this.total);

  final DateTime day;
  final double total;
}

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({DateTime? now}) : _now = now ?? DateTime.now() {
    _seed();
  }

  final DateTime _now;
  final List<Expense> _expenses = <Expense>[];
  double _monthlyBudget = 3000;
  int _idSeq = 0;

  DateTime get now => _now;

  DateTime get today => dateOnly(_now);

  double get monthlyBudget => _monthlyBudget;

  int get count => _expenses.length;

  List<Expense> get allExpenses {
    final sorted = List<Expense>.of(_expenses);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  List<Expense> recent({int limit = 5}) => allExpenses.take(limit).toList();

  List<Expense> expensesInMonth(DateTime month) {
    return allExpenses
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .toList();
  }

  double spentOnDay(DateTime day) {
    var total = 0.0;
    for (final expense in _expenses) {
      if (expense.date.year == day.year &&
          expense.date.month == day.month &&
          expense.date.day == day.day) {
        total += expense.amount;
      }
    }
    return total;
  }

  double spentInMonth(DateTime month) {
    var total = 0.0;
    for (final expense in _expenses) {
      if (expense.date.year == month.year &&
          expense.date.month == month.month) {
        total += expense.amount;
      }
    }
    return total;
  }

  double spentInMonthThroughDay(DateTime month, int day) {
    var total = 0.0;
    for (final expense in _expenses) {
      if (expense.date.year == month.year &&
          expense.date.month == month.month &&
          expense.date.day <= day) {
        total += expense.amount;
      }
    }
    return total;
  }

  double get monthSpent => spentInMonth(_now);

  double get remaining => _monthlyBudget - monthSpent;

  double get todaySpent => spentOnDay(_now);

  double get monthPaceFraction => _now.day / daysInMonth(_now);

  double get monthPaceAmount => _monthlyBudget * monthPaceFraction;

  List<DayTotal> sevenDaysEnding(DateTime end) {
    final base = dateOnly(end);
    return List<DayTotal>.generate(7, (i) {
      final day = DateTime(base.year, base.month, base.day - (6 - i));
      return DayTotal(day, spentOnDay(day));
    });
  }

  List<DayTotal> get lastSevenDays => sevenDaysEnding(_now);

  double get lastSevenDaysTotal =>
      lastSevenDays.fold(0.0, (sum, item) => sum + item.total);

  Map<String, double> categoryTotals(DateTime month) {
    final totals = <String, double>{};
    for (final expense in _expenses) {
      if (expense.date.year == month.year &&
          expense.date.month == month.month) {
        totals[expense.categoryId] =
            (totals[expense.categoryId] ?? 0) + expense.amount;
      }
    }
    return totals;
  }

  List<MapEntry<ExpenseCategory, double>> sortedCategoryTotals(
    DateTime month,
  ) {
    final totals = categoryTotals(month);
    final entries = totals.entries
        .map((e) => MapEntry(categoryById(e.key), e.value))
        .toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  double previousComparisonBase(DateTime monthView) {
    final previous = DateTime(monthView.year, monthView.month - 1, 1);
    final isCurrentMonth =
        monthView.year == _now.year && monthView.month == _now.month;
    if (isCurrentMonth) {
      return spentInMonthThroughDay(previous, _now.day);
    }
    return spentInMonth(previous);
  }

  Expense addExpense({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
  }) {
    final expense = Expense(
      id: 'e${_idSeq++}',
      title: title,
      amount: amount,
      categoryId: categoryId,
      date: date,
    );
    _expenses.add(expense);
    notifyListeners();
    return expense;
  }

  void updateExpense(Expense expense) {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) return;
    _expenses[index] = expense;
    notifyListeners();
  }

  Expense? removeById(String id) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return null;
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Expense expense) {
    if (_expenses.any((e) => e.id == expense.id)) return;
    _expenses.add(expense);
    notifyListeners();
  }

  void setBudget(double value) {
    if (value <= 0) return;
    _monthlyBudget = value;
    notifyListeners();
  }

  void _seed() {
    final now = _now;

    DateTime inMonth(int daysAgo, int hour, int minute) {
      final target = DateTime(now.year, now.month, now.day - daysAgo);
      if (target.month != now.month || target.year != now.year) {
        return DateTime(now.year, now.month, 1, hour, minute);
      }
      return DateTime(target.year, target.month, target.day, hour, minute);
    }

    final previousMonth = DateTime(now.year, now.month - 1, 1);
    final prevLastDay = daysInMonth(previousMonth);

    DateTime inPreviousMonth(int day, int hour, int minute) {
      final safeDay = day.clamp(1, prevLastDay);
      return DateTime(
        previousMonth.year,
        previousMonth.month,
        safeDay,
        hour,
        minute,
      );
    }

    void seed(
      String title,
      double amount,
      String categoryId,
      DateTime date,
    ) {
      _expenses.add(
        Expense(
          id: 'e${_idSeq++}',
          title: title,
          amount: amount,
          categoryId: categoryId,
          date: date,
        ),
      );
    }

    seed('قهوة الصباح', 18, 'food', inMonth(0, 8, 20));
    seed('غداء عمل', 46, 'food', inMonth(0, 13, 10));
    seed('مشوار تاكسي', 32, 'transport', inMonth(1, 18, 5));
    seed('بقالة الأسبوع', 214.5, 'groceries', inMonth(2, 19, 30));
    seed('فاتورة الكهرباء', 186, 'bills', inMonth(3, 10, 0));
    seed('أدوية البرد', 64, 'health', inMonth(5, 17, 45));
    seed('قهوة مع صديق', 26, 'food', inMonth(6, 9, 15));
    seed('تذكرة سينما', 55, 'fun', inMonth(8, 20, 30));
    seed('قميص جديد', 129, 'shopping', inMonth(10, 16, 0));
    seed('عشاء عائلي', 148, 'food', inMonth(12, 21, 0));
    seed('بنزين السيارة', 95, 'transport', inMonth(15, 7, 40));
    seed('اشتراك شهري', 39, 'fun', inMonth(18, 12, 0));
    seed('مخبوزات', 27, 'groceries', inMonth(20, 8, 0));
    seed('هدية عيد ميلاد', 150, 'shopping', inMonth(24, 15, 20));

    seed('بقالة الشهر', 340, 'groceries', inPreviousMonth(4, 18, 0));
    seed('وقود', 200, 'transport', inPreviousMonth(8, 7, 30));
    seed('مطاعم', 300, 'food', inPreviousMonth(12, 21, 0));
    seed('فواتير المنزل', 260, 'bills', inPreviousMonth(17, 11, 0));
    seed('ملابس شتوية', 300, 'shopping', inPreviousMonth(21, 16, 30));
    seed('صيدلية', 70, 'health', inPreviousMonth(26, 13, 0));
    seed('قهوة', 40, 'food', inPreviousMonth(27, 8, 0));
  }
}
