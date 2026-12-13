import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress077/main.dart';

void main() {
  testWidgets('renders the daily checklist home screen', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Stress stress077'), findsOneWidget);
    expect(find.text('No habits yet'), findsOneWidget);
  });
}
