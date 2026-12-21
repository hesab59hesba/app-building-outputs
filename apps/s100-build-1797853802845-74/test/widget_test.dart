import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_74/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress74App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget);
  });
}
