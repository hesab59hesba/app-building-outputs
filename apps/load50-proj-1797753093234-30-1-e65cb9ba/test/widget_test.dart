import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_30_1/main.dart';

void main() {
  testWidgets('renders the daily checklist shell', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
