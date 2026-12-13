import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0033/main.dart';
import 'package:mass_mass0033/state/expense_store.dart';

void main() {
  testWidgets('renders the app with seeded expenses', (tester) async {
    await tester.pumpWidget(MassMass0033App(store: ExpenseStore()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Mass mass0033'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
