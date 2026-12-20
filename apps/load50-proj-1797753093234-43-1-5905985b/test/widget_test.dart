import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_43_1/app.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 done'), findsOneWidget);
  });
}
