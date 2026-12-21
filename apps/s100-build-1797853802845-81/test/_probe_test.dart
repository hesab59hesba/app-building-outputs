import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_81/habit_store.dart';
import 'package:stress_81/main.dart';
import 'package:stress_81/widgets/habit_editor.dart';

Future<void> _useView(WidgetTester tester, Size size, {double scale = 1.35, Brightness brightness = Brightness.light}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  addTearDown(tester.view.resetViewInsets);
}

void main() {
  testWidgets('small dark 135: scroll every tab with seed data', (tester) async {
    await _useView(tester, const Size(320, 640), brightness: Brightness.dark);
    final store = HabitStore.seeded(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final today = find.byKey(const PageStorageKey<String>('today-scroll'));
    await tester.drag(today, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final habits = find.byKey(const PageStorageKey<String>('habits-scroll'));
    await tester.drag(habits, const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final insights = find.byKey(const PageStorageKey<String>('insights-scroll'));
    await tester.drag(insights, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(insights, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('small light 135: empty states and add first habit', (tester) async {
    await _useView(tester, const Size(320, 640), brightness: Brightness.light);
    final store = HabitStore.empty(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Start your daily checklist'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('No habits yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Your trends will appear here'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add your first habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add your first habit'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byKey(const Key('habit-name-field')), 'Stretch');
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-habit-button')),
      150,
      scrollable: find.descendant(
        of: find.byType(HabitEditorSheet),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('0 of 1 habit done'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit and delete flow at 135', (tester) async {
    await _useView(tester, const Size(360, 800));
    final store = HabitStore.seeded(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('manage-h1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('habit-name-field')), 'Evening stretch');
    await tester.ensureVisible(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Evening stretch'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey<String>('manage-h1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('delete-habit-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-habit-button')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this habit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Evening stretch'), findsNothing);
    expect(find.text('4 active'), findsOneWidget);
  });

  testWidgets('all done state', (tester) async {
    await _useView(tester, const Size(400, 1000), scale: 1.0);
    final store = HabitStore.seeded(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Walk 20 minutes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Unplug by 10 pm'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unplug by 10 pm'));
    await tester.pumpAndSettle();
    print('done=${store.doneToday} all=${store.allDoneToday}');
    print('title found: ${find.text('All done for today').evaluate().length}');
    print('5of5 found: ${find.text('5 of 5 habits done').evaluate().length}');
    print('check icons: ${find.byIcon(Icons.check_rounded).evaluate().length}');
    expect(tester.takeException(), isNull);
    expect(find.text('All done for today'), findsOneWidget);
    expect(find.text('All done'), findsOneWidget);
  });

  testWidgets('sheet with keyboard insets at 135', (tester) async {
    await _useView(tester, const Size(360, 800));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    final store = HabitStore.seeded(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today-add-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byKey(const Key('habit-name-field')), 'Keyboard habit');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-habit-button')),
      150,
      scrollable: find.descendant(
        of: find.byType(HabitEditorSheet),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-habit-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('2 of 6 habits done'), findsOneWidget);
  });
}
