import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_81/main.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress81App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 81'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('2 of 5 habits done'), findsOneWidget);

    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 5 habits done'), findsOneWidget);
    expect(find.text('2 left'), findsOneWidget);
  });

  testWidgets('stays readable on every tab at 135 percent text scale', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const Stress81App());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Active habits'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Last 7 days'), findsWidgets);

    await tester.drag(
      find.byKey(const PageStorageKey<String>('insights-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('By habit'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today-add-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('habit-name-field')),
      'Evening stretch',
    );
    await tester.ensureVisible(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('2 of 6 habits done'), findsOneWidget);
  });
}
