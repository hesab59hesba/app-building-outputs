import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress100/main.dart';

void main() {
  testWidgets('renders the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Add exercise'), findsOneWidget);
  });
}
