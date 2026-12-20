import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_29_0/app.dart';

Future<void> scrollTo(
  WidgetTester tester,
  Finder target, {
  Finder? scrollable,
  double delta = 150,
}) async {
  final scroll = scrollable ?? find.byType(Scrollable).first;
  await tester.scrollUntilVisible(target, delta, scrollable: scroll);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the daily checklist on launch', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Move your body'), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('checking off a habit updates progress and streak', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Read 10 pages'));
    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    expect(find.text('Done, 2 day streak'), findsOneWidget);

    await scrollTo(tester, find.text('Daily progress'), delta: -150);
    expect(find.text('3 of 4'), findsOneWidget);

    await scrollTo(tester, find.text('Read 10 pages'));
    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    expect(find.text('Keep your 1 day streak going'), findsOneWidget);

    await scrollTo(tester, find.text('Daily progress'), delta: -150);
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('navigates between habits and insights', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.text('Your habits'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    expect(find.text('Weekly rhythm'), findsOneWidget);
    expect(find.text('79%'), findsOneWidget);

    await scrollTo(tester, find.text('By habit'));
    expect(find.text('By habit'), findsOneWidget);
  });

  testWidgets('renders with the dark color scheme', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Daily checklist'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adds a habit and stays readable at 135% on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await scrollTo(tester, find.text('Add a habit'));
    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final sheetScrollable = find
        .descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.enterText(
      find.byType(TextFormField).first,
      'Stretch for five minutes',
    );
    await scrollTo(tester, find.text('Add habit'), scrollable: sheetScrollable);
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();

    expect(find.textContaining('added to your checklist'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Your habits'), findsOneWidget);

    await scrollTo(tester, find.text('Stretch for five minutes'));
    expect(find.text('Stretch for five minutes'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Weekly rhythm'));
    expect(find.text('Weekly rhythm'), findsOneWidget);

    await scrollTo(tester, find.text('Stretch for five minutes'));
    expect(find.text('Stretch for five minutes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
