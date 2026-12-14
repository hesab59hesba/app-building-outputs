import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_115/main.dart';

void main() {
  testWidgets('workout log home screen renders', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('New workout'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsWidgets);
    expect(find.text('No workouts yet'), findsOneWidget);
  });
}
