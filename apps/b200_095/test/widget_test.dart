import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_095/main.dart';

void main() {
  testWidgets('workout log shows its empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tester.pumpAndSettle();

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.text('Add exercise'), findsWidgets);
    expect(find.byIcon(Icons.fitness_center), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
