import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_14_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const Load141App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Your habits'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('1 of 3 complete'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 3 complete'), findsOneWidget);
  });
}
