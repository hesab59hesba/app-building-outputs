import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress013/main.dart';

void main() {
  testWidgets('smoke test: app renders the expense tracker home screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);
  });
}
