import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress068/main.dart';

void main() {
  testWidgets('smoke: expense list renders and the add sheet opens',
      (tester) async {
    await tester.pumpWidget(const StressStress068App());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Bus pass'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-expense-fab')));
    await tester.pumpAndSettle();

    expect(find.text('New expense'), findsOneWidget);
  });
}
