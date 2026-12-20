import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_7_1/main.dart';

void main() {
  testWidgets('shows the today checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Drink water'), findsWidgets);
  });
}
