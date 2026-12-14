import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_092/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Bound b200_092'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.textContaining('complete'), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
