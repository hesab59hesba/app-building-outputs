import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_005/main.dart';
import 'package:bound_b200_005/workout_log.dart';

void main() {
  testWidgets('workout log renders and shows saved workouts', (tester) async {
    await tester.pumpWidget(WorkoutLogApp(log: WorkoutLog.seeded()));

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.text('New workout'), findsOneWidget);
    expect(find.byIcon(Icons.fitness_center), findsWidgets);
  });
}
