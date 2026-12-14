import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_172/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text('Today\u2019s checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(5));
  });
}
