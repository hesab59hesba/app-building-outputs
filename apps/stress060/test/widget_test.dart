import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress060/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (tester) async {
    await tester.pumpWidget(const StressStress060App());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-exercise-fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('exercise-name-field')), 'Bench press');
    await tester.tap(find.byKey(const Key('save-exercise-button')));
    await tester.pumpAndSettle();

    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('0/3 sets · 8 reps each'), findsOneWidget);
  });
}
