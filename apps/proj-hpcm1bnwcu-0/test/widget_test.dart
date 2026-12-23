import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daily_expenses/main.dart';

void main() {
  testWidgets('Daily Expenses smoke test covers entry, tabs and dark mode',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const DailyExpensesApp());
    await tester.pumpAndSettle();

    expect(find.text('مصروفاتي'), findsOneWidget);
    expect(find.text('مصروف جديد'), findsOneWidget);

    await tester.tap(find.text('مصروف جديد'));
    await tester.pumpAndSettle();
    expect(find.text('حفظ المصروف'), findsOneWidget);
    expect(find.text('الفئة'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '75');
    await tester.ensureVisible(find.text('حفظ المصروف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ المصروف'));
    await tester.pumpAndSettle();

    expect(find.text('مصروفاتي'), findsOneWidget);

    await tester.tap(find.text('السجل').last);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('كل المصروفات'), findsOneWidget);

    await tester.tap(find.text('التحليل').last);
    await tester.pumpAndSettle();
    expect(find.text('إجمالي الإنفاق'), findsOneWidget);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(find.text('إجمالي الإنفاق'), findsOneWidget);
  });
}
