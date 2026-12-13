import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress085/main.dart';

void main() {
  testWidgets('renders the workout log and records an entry', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No exercises logged yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-exercise-fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('exercise-name-field')), 'Bench press');
    await tester.enterText(find.byKey(const Key('exercise-sets-field')), '3');
    await tester.enterText(find.byKey(const Key('exercise-reps-field')), '10');
    await tester.tap(find.byKey(const Key('save-exercise-button')));
    await tester.pumpAndSettle();

    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('0 of 3 sets \u00b7 10 reps per set'), findsOneWidget);
    expect(find.byKey(const Key('summary-line')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 sets \u00b7 10 reps per set'), findsOneWidget);
  });
}
