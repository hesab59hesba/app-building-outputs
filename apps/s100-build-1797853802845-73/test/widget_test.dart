import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_73/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const Stress73App());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Add a habit'),
      findsOneWidget,
    );
  });
}
