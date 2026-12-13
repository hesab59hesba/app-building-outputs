import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress062/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsAtLeastNWidgets(3));
  });
}
