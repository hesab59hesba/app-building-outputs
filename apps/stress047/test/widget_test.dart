import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress047/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Daily Checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsAtLeastNWidgets(3));

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();

    expect(find.text('All done — great job! 🎉'), findsNothing);
  });
}
