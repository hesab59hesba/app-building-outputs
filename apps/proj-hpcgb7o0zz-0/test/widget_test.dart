import 'package:day_counter/main.dart';
import 'package:day_counter/models/counter_entry.dart';
import 'package:day_counter/state/counter_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime fixedToday = DateTime(2026, 12, 23);

  CounterStore buildStore() {
    return CounterStore(
      clock: () => fixedToday,
      entries: [
        CounterEntry(
          id: 'sara',
          person: 'Sara',
          event: 'Learning Flutter',
          startDate: shiftDays(fixedToday, -100),
        ),
        CounterEntry(
          id: 'walk',
          event: 'Morning walk',
          startDate: shiftDays(fixedToday, -12),
        ),
      ],
    );
  }

  testWidgets('shows the day counter home with counters and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(DayCounterApp(store: buildStore()));
    await tester.pumpAndSettle();

    expect(find.text('Day Counter'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Counters'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Learning Flutter'), findsOneWidget);
    expect(find.text('For Sara'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.byKey(const Key('new-counter-button')), findsOneWidget);
  });

  testWidgets('one tap reset sets the count to zero and undo restores it', (
    tester,
  ) async {
    await tester.pumpWidget(DayCounterApp(store: buildStore()));
    await tester.pumpAndSettle();

    final Finder resetButton = find.byKey(const Key('reset-sara'));
    expect(tester.widget<FilledButton>(resetButton).onPressed, isNotNull);

    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(find.text('100'), findsNothing);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Started today'), findsOneWidget);
    expect(tester.widget<FilledButton>(resetButton).onPressed, isNull);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('100'), findsOneWidget);
    expect(find.text('Started today'), findsNothing);
    expect(tester.widget<FilledButton>(resetButton).onPressed, isNotNull);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('adds a counter for a person and event from the sheet', (
    tester,
  ) async {
    final CounterStore store = buildStore();
    await tester.pumpWidget(DayCounterApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new-counter-button')));
    await tester.pumpAndSettle();

    expect(find.text('New counter'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('event-field')),
      'First marathon',
    );
    await tester.enterText(find.byKey(const Key('person-field')), 'Layla');
    await tester.pump();

    await tester.tap(find.byKey(const Key('submit-button')));
    await tester.pumpAndSettle();

    expect(store.entries.first.event, 'First marathon');
    expect(store.entries.first.person, 'Layla');
    expect(find.text('First marathon'), findsOneWidget);
    expect(find.text('For Layla'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('stays readable at 135 percent text scale on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(DayCounterApp(store: buildStore()));
    await tester.pumpAndSettle();

    expect(find.text('Learning Flutter'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(find.text('Sara'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Morning walk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
