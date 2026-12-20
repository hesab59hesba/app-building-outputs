import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_8_1/app.dart';

void main() {
  testWidgets('shows the daily checklist and navigates between sections', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('My habits'), findsWidgets);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
  });
}
