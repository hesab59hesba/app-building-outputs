import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_30/main.dart';
import 'package:stress_30/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit',
      (tester) async {
    final store = HabitStore(clock: () => DateTime(2026, 12, 21, 9));
    addTearDown(store.dispose);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(Stress30App(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Box breathing'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Box breathing'), findsOneWidget);

    await tester.tap(find.text('Box breathing'));
    await tester.pumpAndSettle();

    expect(store.doneToday, 1);
  });
}
