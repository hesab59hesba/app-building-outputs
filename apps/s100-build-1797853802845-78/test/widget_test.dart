import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_78/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const Stress78App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
