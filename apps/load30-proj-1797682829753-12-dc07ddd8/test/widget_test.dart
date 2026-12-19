import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_12/app.dart';
import 'package:load_test_12/state/habit_store.dart';

Future<void> _dragUntilFound(
  WidgetTester tester,
  Finder finder,
  Key scrollKey,
) async {
  for (var i = 0; i < 12 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byKey(scrollKey), const Offset(0, -450));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('shows today checklist and navigation',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final HabitStore store = HabitStore(
      clock: () => DateTime(2026, 12, 19, 9, 30),
    );
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('all sections stay usable at 135% text in dark mode', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final HabitStore store = HabitStore(
      clock: () => DateTime(2026, 12, 19, 14, 5),
    );
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    await _dragUntilFound(
      tester,
      find.byKey(const Key('today-new-habit-button')),
      const PageStorageKey<String>('today-scroll'),
    );
    expect(find.byKey(const Key('today-new-habit-button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    await _dragUntilFound(
      tester,
      find.byKey(const Key('habits-new-habit-button')),
      const PageStorageKey<String>('habits-scroll'),
    );
    expect(find.byKey(const Key('habits-new-habit-button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    await _dragUntilFound(
      tester,
      find.text('Habit streaks'),
      const PageStorageKey<String>('progress-scroll'),
    );
    expect(find.text('Habit streaks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
