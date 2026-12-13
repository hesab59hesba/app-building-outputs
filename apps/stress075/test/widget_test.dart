import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress075/main.dart';

void main() {
  testWidgets('renders the workout log with seeded entries', (tester) async {
    await tester.pumpWidget(StressStress075App());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('3 sets × 8 reps @ 60 kg'), findsOneWidget);
    expect(find.widgetWithText(FloatingActionButton, 'Log exercise'),
        findsOneWidget);
  });
}
