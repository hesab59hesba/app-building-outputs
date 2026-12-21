import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_81/habit_store.dart';
import 'package:stress_81/main.dart';
import 'package:stress_81/screens/today_screen.dart';

void main() {
  testWidgets('debug empty today layout', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final store = HabitStore.empty(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(TodayScreen));
    print('body constraints: ${tester.getSize(find.byType(TodayScreen))}');
    print('nav bar: ${tester.getRect(find.byType(NavigationBar))}');
    print('scroll: ${tester.getRect(find.byKey(const PageStorageKey<String>('today-scroll')))}');
    print('title: ${tester.getRect(find.text('Start your daily checklist'))}');
    print('button text: ${tester.getRect(find.text('Add your first habit'))}');
    final scrollable = tester.state<ScrollableState>(find.descendant(of: find.byType(TodayScreen), matching: find.byType(Scrollable)).first);
    print('scroll offset: ${scrollable.position.pixels} max=${scrollable.position.maxScrollExtent} viewport=${scrollable.position.viewportDimension}');
    final ctxText = find.text('Start your daily checklist');
    print('ctx ${ctx.widget.runtimeType} title size ${tester.getSize(ctxText)}');
    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    print('after tabs: button text: ${tester.getRect(find.text('Add your first habit'))}');
    final s2 = tester.state<ScrollableState>(find.descendant(of: find.byType(TodayScreen), matching: find.byType(Scrollable)).first);
    print('after tabs scroll offset: ${s2.position.pixels} max=${s2.position.maxScrollExtent} viewport=${s2.position.viewportDimension}');
  });

  testWidgets('debug seeded 400x1000 layout', (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = HabitStore.seeded(now: DateTime(2026, 12, 21, 9, 0));
    await tester.pumpWidget(Stress81App(store: store));
    await tester.pumpAndSettle();
    for (final h in store.habits) {
      final f = find.text(h.name);
      print('${h.name}: ${f.evaluate().isEmpty ? 'not built' : tester.getRect(f.first)}');
    }
    print('button add: ${tester.getRect(find.byKey(const Key('today-add-button')))}');
    final scrollable = tester.state<ScrollableState>(find.descendant(of: find.byType(TodayScreen), matching: find.byType(Scrollable)).first);
    print('scroll offset: ${scrollable.position.pixels} max=${scrollable.position.maxScrollExtent} viewport=${scrollable.position.viewportDimension}');
  });
}
