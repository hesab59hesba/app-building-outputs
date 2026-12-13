import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress082/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
