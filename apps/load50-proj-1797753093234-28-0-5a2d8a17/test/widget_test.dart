import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_28_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and updates progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      HabitTrackerApp(initialToday: DateTime(2026, 12, 20)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Read 20 pages'), findsOneWidget);
    expect(find.text('2 of 5'), findsOneWidget);

    await tester.tap(find.text('Read 20 pages'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 5'), findsOneWidget);
  });
}
