import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fallback_probe_0/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
