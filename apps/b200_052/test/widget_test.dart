import 'package:bound_b200_052/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
