import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress037/main.dart';

void main() {
  testWidgets('builds the habit checklist app shell', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Stress stress037'), findsOneWidget);
    expect(find.textContaining('completed'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
