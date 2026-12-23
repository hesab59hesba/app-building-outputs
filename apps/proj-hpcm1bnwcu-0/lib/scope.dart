import 'package:flutter/widgets.dart';

import 'store.dart';

class ExpenseScope extends InheritedNotifier<ExpenseStore> {
  const ExpenseScope({
    super.key,
    required ExpenseStore store,
    required super.child,
  }) : super(notifier: store);

  static ExpenseStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ExpenseScope>();
    assert(scope != null, 'ExpenseScope is missing above this context');
    return scope!.notifier!;
  }

  static ExpenseStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ExpenseScope>();
    assert(scope != null, 'ExpenseScope is missing above this context');
    return scope!.notifier!;
  }
}
