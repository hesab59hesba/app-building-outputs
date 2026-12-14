import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_022/main.dart';

void main() {
  testWidgets('shows the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text("Today's Habits"), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
