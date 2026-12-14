import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_152/main.dart';

void main() {
  testWidgets('renders the habit tracker with a daily checklist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
