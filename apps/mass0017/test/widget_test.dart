import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0017/main.dart';
import 'package:mass_mass0017/state/habit_store.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(MassMass0017App(store: HabitStore()));

    expect(find.text('Mass mass0017'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('Read 20 minutes'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
