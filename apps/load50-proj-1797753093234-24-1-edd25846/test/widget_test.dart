import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_24_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and core navigation', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
