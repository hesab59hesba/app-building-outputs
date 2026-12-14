import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_145/main.dart';

void main() {
  testWidgets('shows the workout log empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());
    await tester.pumpAndSettle();

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
