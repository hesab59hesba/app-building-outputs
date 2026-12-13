import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress025/main.dart';

void main() {
  testWidgets('smoke test: workout log renders with seeded workouts',
      (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tester.pumpAndSettle();

    expect(find.text('Stress stress025'), findsOneWidget);
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('Pull-Ups'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
