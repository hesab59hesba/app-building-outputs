import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_20_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('can check off a habit and open the add sheet', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4 habits complete'), findsOneWidget);

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
  });
}
