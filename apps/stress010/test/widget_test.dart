import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress010/main.dart';

void main() {
  testWidgets('renders the workout log with seeded entries', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('5 sets × 5 reps @ 60 kg'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
