import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load19/main.dart';
import 'package:load_test_b2load19/store.dart';

void main() {
  testWidgets('renders the reminder list and supports toggling done',
      (tester) async {
    await tester.pumpWidget(PetCareApp(store: ReminderStore()));

    // Core chrome and seed data are visible.
    expect(find.text('Load test b2load19'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Bella · Feed'), findsOneWidget);
    expect(find.text('3 to do'), findsOneWidget);

    // Marking the first reminder done updates the pending count.
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('2 to do'), findsOneWidget);
  });
}
