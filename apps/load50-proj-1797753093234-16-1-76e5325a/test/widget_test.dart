import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_16_1/main.dart';

void main() {
  testWidgets('habit tracker shows the daily checklist', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Drink water'), findsWidgets);
    expect(find.text('Habits'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
  });
}
